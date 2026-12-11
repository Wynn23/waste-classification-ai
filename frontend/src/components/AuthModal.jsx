import React, { useState, useEffect } from 'react';
import { loginUser, registerUser } from '../services/api';

const inputCls = 'w-full border-2 border-ink bg-panel px-3 py-2 text-sm text-ink placeholder:text-ink-soft/50 focus:outline-none focus:ring-2 focus:ring-signal';

export default function AuthModal({ isOpen, onClose, onAuthSuccess }) {
  const [activeTab, setActiveTab] = useState('login');
  const [showPassword, setShowPassword] = useState(false);
  const [isLoading, setIsLoading] = useState(false);
  const [errorMessage, setErrorMessage] = useState(null);

  const [loginForm, setLoginForm] = useState({
    username_or_email: '',
    password: '',
  });

  const [registerForm, setRegisterForm] = useState({
    username: '',
    email: '',
    full_name: '',
    password: '',
    confirmPassword: '',
  });

  useEffect(() => {
    if (!isOpen) return;
    const onKey = (e) => {
      if (e.key === 'Escape') onClose();
    };
    document.addEventListener('keydown', onKey);
    return () => document.removeEventListener('keydown', onKey);
  }, [isOpen, onClose]);

  if (!isOpen) return null;

  const handleLoginSubmit = async (e) => {
    e.preventDefault();
    setErrorMessage(null);

    if (!loginForm.username_or_email || !loginForm.password) {
      setErrorMessage('Harap isi username/email dan kata sandi.');
      return;
    }

    setIsLoading(true);
    try {
      const res = await loginUser(loginForm);
      onAuthSuccess(res.user, 'Selamat datang kembali! Anda berhasil masuk.');
      onClose();
    } catch (err) {
      setErrorMessage(err.message || 'Gagal masuk. Periksa kembali akun Anda.');
    } finally {
      setIsLoading(false);
    }
  };

  const handleRegisterSubmit = async (e) => {
    e.preventDefault();
    setErrorMessage(null);

    if (!registerForm.username || !registerForm.email || !registerForm.password) {
      setErrorMessage('Harap lengkapi semua field yang wajib diisi.');
      return;
    }

    if (registerForm.username.length < 3) {
      setErrorMessage('Username minimal 3 karakter.');
      return;
    }

    if (registerForm.password.length < 6) {
      setErrorMessage('Kata sandi minimal 6 karakter.');
      return;
    }

    if (registerForm.password !== registerForm.confirmPassword) {
      setErrorMessage('Konfirmasi kata sandi tidak cocok.');
      return;
    }

    setIsLoading(true);
    try {
      const res = await registerUser({
        username: registerForm.username,
        email: registerForm.email,
        full_name: registerForm.full_name,
        password: registerForm.password,
      });
      onAuthSuccess(res.user, 'Pendaftaran berhasil! Akun Anda siap digunakan.');
      onClose();
    } catch (err) {
      setErrorMessage(err.message || 'Gagal mendaftar akun.');
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center overflow-y-auto bg-ink/60 p-4 animate-fadeIn"
      onClick={onClose}
    >
      <div
        className="relative my-auto w-full max-w-md border-2 border-ink bg-panel shadow-[10px_10px_0_0_#122A1C]"
        onClick={(e) => e.stopPropagation()}
        role="dialog"
        aria-modal="true"
        aria-labelledby="auth-title"
      >
        <button
          type="button"
          onClick={onClose}
          className="absolute right-3 top-3 grid h-8 w-8 place-items-center border-2 border-ink/15 text-ink-soft transition-colors hover:border-ink hover:text-ink"
          aria-label="Tutup"
        >
          <svg className="h-4 w-4" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
            <line x1="18" y1="6" x2="6" y2="18" />
            <line x1="6" y1="6" x2="18" y2="18" />
          </svg>
        </button>

        <div className="border-b-2 border-ink p-6 pb-5">
          <div className="flex items-center gap-2.5">
            <span className="grid h-9 w-9 place-items-center border-2 border-ink bg-ink text-signal">
              <svg className="h-5 w-5" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                <path d="M19 21v-2a4 4 0 0 0-4-4H9a4 4 0 0 0-4 4v2" />
                <circle cx="12" cy="7" r="4" />
              </svg>
            </span>
            <span className="archivo-expanded text-base font-extrabold tracking-tight">WASTEAI</span>
          </div>
          <h2 id="auth-title" className="mt-4 text-2xl font-extrabold leading-tight">
            {activeTab === 'login' ? 'Masuk ke akun Anda' : 'Buat akun baru'}
          </h2>
          <p className="mt-1 text-small text-ink-soft">
            {activeTab === 'login'
              ? 'Riwayat dan poin tersimpan permanen setelah masuk.'
              : 'Simpan riwayat klasifikasi dan poin di semua perangkat.'}
          </p>
        </div>

        <div className="p-6">
          {/* Tab switcher */}
          <div className="mb-5 grid grid-cols-2 border-2 border-ink">
            <button
              type="button"
              onClick={() => { setActiveTab('login'); setErrorMessage(null); }}
              className={`py-2 text-sm font-bold transition-colors ${
                activeTab === 'login' ? 'bg-ink text-panel' : 'bg-panel text-ink-soft hover:text-ink'
              }`}
            >
              Masuk
            </button>
            <button
              type="button"
              onClick={() => { setActiveTab('register'); setErrorMessage(null); }}
              className={`border-l-2 border-ink py-2 text-sm font-bold transition-colors ${
                activeTab === 'register' ? 'bg-ink text-panel' : 'bg-panel text-ink-soft hover:text-ink'
              }`}
            >
              Daftar
            </button>
          </div>

          {errorMessage && (
            <div className="mb-5 border-2 border-brick bg-brick/10 p-3 text-small font-semibold text-brick">
              {errorMessage}
            </div>
          )}

          {activeTab === 'login' && (
            <form onSubmit={handleLoginSubmit} className="space-y-4">
              <div>
                <label htmlFor="login-id" className="mb-1.5 block text-micro font-bold text-ink-soft">
                  Username atau email
                </label>
                <input
                  id="login-id"
                  type="text"
                  required
                  placeholder="contoh: user123"
                  value={loginForm.username_or_email}
                  onChange={(e) => setLoginForm({ ...loginForm, username_or_email: e.target.value })}
                  className={inputCls}
                />
              </div>

              <div>
                <label htmlFor="login-pass" className="mb-1.5 block text-micro font-bold text-ink-soft">
                  Kata sandi
                </label>
                <div className="relative">
                  <input
                    id="login-pass"
                    type={showPassword ? 'text' : 'password'}
                    required
                    placeholder="Masukkan kata sandi"
                    value={loginForm.password}
                    onChange={(e) => setLoginForm({ ...loginForm, password: e.target.value })}
                    className={`${inputCls} pr-16`}
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="absolute right-2 top-1/2 -translate-y-1/2 px-1 text-micro font-bold text-ink-soft hover:text-ink"
                  >
                    {showPassword ? 'Sembunyikan' : 'Lihat'}
                  </button>
                </div>
              </div>

              <button
                type="submit"
                disabled={isLoading}
                className="mt-1 w-full border-2 border-ink bg-signal py-2.5 text-sm font-extrabold text-ink transition-colors hover:bg-signal-deep disabled:opacity-50"
              >
                {isLoading ? 'Memproses…' : 'Masuk'}
              </button>
            </form>
          )}

          {activeTab === 'register' && (
            <form onSubmit={handleRegisterSubmit} className="space-y-3.5">
              <div>
                <label htmlFor="reg-name" className="mb-1.5 block text-micro font-bold text-ink-soft">
                  Nama lengkap, opsional
                </label>
                <input
                  id="reg-name"
                  type="text"
                  placeholder="Nama Anda"
                  value={registerForm.full_name}
                  onChange={(e) => setRegisterForm({ ...registerForm, full_name: e.target.value })}
                  className={inputCls}
                />
              </div>

              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                <div>
                  <label htmlFor="reg-user" className="mb-1.5 block text-micro font-bold text-ink-soft">
                    Username
                  </label>
                  <input
                    id="reg-user"
                    type="text"
                    required
                    placeholder="budi99"
                    value={registerForm.username}
                    onChange={(e) => setRegisterForm({ ...registerForm, username: e.target.value })}
                    className={inputCls}
                  />
                </div>
                <div>
                  <label htmlFor="reg-email" className="mb-1.5 block text-micro font-bold text-ink-soft">
                    Email
                  </label>
                  <input
                    id="reg-email"
                    type="email"
                    required
                    placeholder="nama@domain.com"
                    value={registerForm.email}
                    onChange={(e) => setRegisterForm({ ...registerForm, email: e.target.value })}
                    className={inputCls}
                  />
                </div>
              </div>

              <div>
                <label htmlFor="reg-pass" className="mb-1.5 block text-micro font-bold text-ink-soft">
                  Kata sandi, minimal 6 karakter
                </label>
                <div className="relative">
                  <input
                    id="reg-pass"
                    type={showPassword ? 'text' : 'password'}
                    required
                    placeholder="Buat kata sandi"
                    value={registerForm.password}
                    onChange={(e) => setRegisterForm({ ...registerForm, password: e.target.value })}
                    className={`${inputCls} pr-16`}
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword(!showPassword)}
                    className="absolute right-2 top-1/2 -translate-y-1/2 px-1 text-micro font-bold text-ink-soft hover:text-ink"
                  >
                    {showPassword ? 'Sembunyikan' : 'Lihat'}
                  </button>
                </div>
              </div>

              <div>
                <label htmlFor="reg-confirm" className="mb-1.5 block text-micro font-bold text-ink-soft">
                  Konfirmasi kata sandi
                </label>
                <input
                  id="reg-confirm"
                  type={showPassword ? 'text' : 'password'}
                  required
                  placeholder="Ulangi kata sandi"
                  value={registerForm.confirmPassword}
                  onChange={(e) => setRegisterForm({ ...registerForm, confirmPassword: e.target.value })}
                  className={inputCls}
                />
              </div>

              <button
                type="submit"
                disabled={isLoading}
                className="mt-1 w-full border-2 border-ink bg-signal py-2.5 text-sm font-extrabold text-ink transition-colors hover:bg-signal-deep disabled:opacity-50"
              >
                {isLoading ? 'Mendaftarkan…' : 'Buat akun'}
              </button>
            </form>
          )}
        </div>
      </div>
    </div>
  );
}
