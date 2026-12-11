(function () {
  "use strict";

  var REPO = "Wynn23/waste-classification-ai";
  var RELEASES_PAGE = "https://github.com/" + REPO + "/releases";
  var LATEST_API = "https://api.github.com/repos/" + REPO + "/releases/latest";

  var els = {
    meta: document.getElementById("releaseMeta"),
    version: document.getElementById("specVersion"),
    size: document.getElementById("specSize"),
    date: document.getElementById("specDate")
  };

  function formatBytes(bytes) {
    if (!bytes || bytes <= 0) return "—";
    var mb = bytes / (1024 * 1024);
    if (mb >= 1) return mb.toFixed(1) + " MB";
    return Math.max(1, Math.round(bytes / 1024)) + " KB";
  }

  function formatDate(iso) {
    if (!iso) return "—";
    var date = new Date(iso);
    if (isNaN(date.getTime())) return "—";
    return new Intl.DateTimeFormat("id-ID", {
      day: "numeric",
      month: "short",
      year: "numeric"
    }).format(date);
  }

  function setDownloadTargets(url) {
    var links = document.querySelectorAll("[data-download]");
    for (var i = 0; i < links.length; i++) {
      links[i].href = url;
    }
  }

  async function loadLatestRelease() {
    setDownloadTargets(RELEASES_PAGE + "/latest");

    try {
      var response = await fetch(LATEST_API, {
        headers: { Accept: "application/vnd.github+json" }
      });
      if (!response.ok) {
        throw new Error("HTTP " + response.status);
      }

      var data = await response.json();
      var assets = data.assets || [];
      var apk = assets.filter(function (asset) {
        return /\.apk$/i.test(asset.name);
      })[0];

      if (els.version) els.version.textContent = data.tag_name || "—";
      if (els.date) els.date.textContent = formatDate(data.published_at);

      if (apk) {
        if (els.size) els.size.textContent = formatBytes(apk.size);
        if (els.meta) {
          els.meta.textContent =
            data.tag_name +
            " · " +
            formatBytes(apk.size) +
            " · " +
            formatDate(data.published_at) +
            " · " +
            (apk.download_count || 0) +
            " unduhan";
        }
        setDownloadTargets(apk.browser_download_url);
      } else {
        if (els.size) els.size.textContent = "—";
        if (els.meta) {
          els.meta.textContent =
            "Rilis " + data.tag_name + " tersedia, tetapi belum ada berkas APK.";
        }
        setDownloadTargets(data.html_url || RELEASES_PAGE);
      }
    } catch (error) {
      if (els.meta) {
        els.meta.textContent =
          "Info rilis otomatis belum tersedia. Tombol unduh membuka halaman GitHub Releases.";
      }
      setDownloadTargets(RELEASES_PAGE);
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", loadLatestRelease);
  } else {
    loadLatestRelease();
  }
})();
