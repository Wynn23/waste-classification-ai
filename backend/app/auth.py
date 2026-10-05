"""
Authentication & Security Module untuk WasteAI
Menggunakan JWT (JSON Web Token) dan bcrypt hashing langsung
"""

import os
from datetime import datetime, timedelta
from typing import Optional
try:
    import jwt
    # Guard: paket `jwt` (python-jwt 1.3.1) menimpa `PyJWT` -> tidak ada encode/decode
    if not hasattr(jwt, "encode") or not hasattr(jwt, "PyJWTError"):
        raise ImportError(
            "Paket `jwt` yang salah terpasang (python-jwt) menimpa `PyJWT`. "
            "Fix: pip uninstall -y jwt; pip install 'PyJWT>=2.8.0'"
        )
except ImportError as e:
    raise ImportError(
        f"JWT backend gagal load: {e}. "
        "Pastikan `PyJWT` terpasang, bukan `jwt`: pip uninstall -y jwt; pip install 'PyJWT>=2.8.0'"
    ) from e
import bcrypt
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from .database import get_db, User

# Konfigurasi Secret Key & JWT
SECRET_KEY = os.getenv("JWT_SECRET_KEY", "wasteai-super-secret-jwt-key-2026-semester7-tubes")
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES", "1440"))  # Default 24 jam (1440 menit)

# Bearer Token Scheme untuk FastAPI Swagger & Header extraction
security = HTTPBearer(auto_error=False)


def get_password_hash(password: str) -> str:
    """Generate bcrypt hash dari plain password"""
    pwd_bytes = password.encode('utf-8')[:72]
    salt = bcrypt.gensalt()
    return bcrypt.hashpw(pwd_bytes, salt).decode('utf-8')


def verify_password(plain_password: str, hashed_password: str) -> bool:
    """Verifikasi kecocokan plain password dengan hash"""
    try:
        pwd_bytes = plain_password.encode('utf-8')[:72]
        hash_bytes = hashed_password.encode('utf-8')
        return bcrypt.checkpw(pwd_bytes, hash_bytes)
    except Exception:
        return False


def create_access_token(data: dict, expires_delta: Optional[timedelta] = None) -> str:
    """Membuat JWT token baru"""
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    
    to_encode.update({"exp": expire, "iat": datetime.utcnow()})
    encoded_jwt = jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)
    return encoded_jwt


def decode_access_token(token: str) -> Optional[dict]:
    """Mendekode dan memvalidasi JWT token"""
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        return payload
    except jwt.PyJWTError:
        return None


def get_current_user_optional(
    auth: Optional[HTTPAuthorizationCredentials] = Depends(security),
    db: Session = Depends(get_db)
) -> Optional[User]:
    """
    Dependency opsional untuk mengambil user saat ini dari token JWT jika ada.
    Jika tidak ada header Authorization atau token tidak valid, mengembalikan None.
    """
    if not auth or not auth.credentials:
        return None
    
    payload = decode_access_token(auth.credentials)
    if not payload:
        return None
    
    user_id = payload.get("sub")
    if not user_id:
        return None
    
    try:
        user = db.query(User).filter(User.id == int(user_id)).first()
        return user
    except Exception:
        return None


def get_current_user(
    auth: Optional[HTTPAuthorizationCredentials] = Depends(security),
    db: Session = Depends(get_db)
) -> User:
    """
    Dependency wajib untuk proteksi endpoint.
    Jika token tidak ada atau tidak valid, melempar HTTP 401 Unauthorized.
    """
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Sesi telah berakhir atau token tidak valid. Silakan login kembali.",
        headers={"WWW-Authenticate": "Bearer"},
    )
    
    if not auth or not auth.credentials:
        raise credentials_exception
    
    payload = decode_access_token(auth.credentials)
    if not payload:
        raise credentials_exception
    
    user_id = payload.get("sub")
    if not user_id:
        raise credentials_exception
    
    user = db.query(User).filter(User.id == int(user_id)).first()
    if user is None:
        raise credentials_exception
    
    return user
