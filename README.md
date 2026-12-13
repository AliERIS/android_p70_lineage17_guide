# Lenovo P70-A (MT6752) — LineageOS 17.1 (Android 10) Port ve Kurulum Rehberi

Bu depo, **Lenovo P70-A** (`p70` / `pisety`, MediaTek MT6752) cihazı için hazırlanmış **LineageOS 17.1 (Android 10 / `QQ3A.200805.001`)** portunun yerel manifest dosyasını, kaynak kod yamalarını (`patches/`), konteyner derleme ortamını ve adım adım kurulum / derleme rehberini içerir.

> **Önemli Not:** Kurulum öncesi TWRP üzerinden mutlaka tam yedek (**Boot, System, Data, NVRAM/NVDATA**) almanız önerilir. System-as-Root (SAR) yapısı nedeniyle `wipe` ve `flash` adımlarının dikkatle uygulanması gerekir.

---

## Ekran Görüntüleri

<table>
  <tr>
    <td align="center"><img src="screenshots/01-home.png" width="210" /><br /><sub>Ana Ekran</sub></td>
    <td align="center"><img src="screenshots/02-quick-settings.png" width="210" /><br /><sub>Hızlı Ayarlar (Android 10)</sub></td>
    <td align="center"><img src="screenshots/03-settings.png" width="210" /><br /><sub>Ayarlar</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="screenshots/04-about-phone.png" width="210" /><br /><sub>Telefon Hakkında</sub></td>
    <td align="center"><img src="screenshots/05-android-version.png" width="210" /><br /><sub>Android 10 / LineageOS 17.1</sub></td>
    <td></td>
  </tr>
</table>

---

## Donanım ve Port Özellikleri

Bu sürüm [Linux 3.10.108 (`lineage-17.1`)](https://github.com/AliERIS/android_kernel_lenovo_pisety/tree/lineage-17.1) çekirdeği üzerine portlanmıştır:

- **Sistem:** Android 10 (LineageOS 17.1), System-as-Root (`first_stage_mount`), `ext4` bölümleme, SELinux kuralları
- **Çekirdek Geriye Dönük Yamaları (Backports):** `PR_CAP_AMBIENT` ve `memfd_create` (`arm64` / `compat arm32`) sistem çağrıları (`ART JIT cache` desteği)
- **Uyumluluk Katmanları:** Legacy MediaTek Oreo/Pie kullanıcı alanı kütüphaneleri için `android::Parcel` ABI uyumluluğu, `libshim_icu58` ve Power HAL 1.0 (`android.hardware.power@1.0-service`) düzeltmeleri
- **Çalışan Bileşenler:**
  - Ekran, dokunmatik, parlaklık, döndürme ve HWC/SF görüntü hattı
  - Wi-Fi, Bluetooth ve ADB
  - Ön & arka kamera (`2/2` kamera sensörü)
  - Ses (hoparlör, ahize, mikrofon, medya oynatma)
  - RIL / Hücresel modem (`MOLY.LR9...`), GPS (`/dev/stpgps`), FM Radyo (`/dev/fm`) ve sensörler (`6/6`)

> **IMEI / NVRAM Notu:** Cihazınızın mevcut NVRAM bölümünde IMEI kayıtları silinmişse veya temiz flash sonrası ağ kaydı oluşmazsa, önceden aldığınız TWRP **NVRAM / NVDATA** yedeğini geri yüklemeniz gerekir.

---

## Hazır İmajlar ile Kurulum (Releases)

Derlenmiş kuruluma hazır dosyaları [**Releases (`v20261213`)**](https://github.com/AliERIS/android_p70_lineage17_guide/releases/tag/v20261213) sayfasından indirebilirsiniz:

- `lineage-17.1-20261213-UNOFFICIAL-p70.zip`
- `boot.img`
- `lineage-17.1-20261213-UNOFFICIAL-p70.zip.sha256sum`

### TWRP Üzerinden Kurulum Adımları

1. Cihazınızı **TWRP Recovery** modunda başlatın ve mevcut **Boot / System / Data / NVRAM** yedeğinizi alın.
2. **Wipe → Format Data** (veya **Advanced Wipe → Dalvik / ART Cache, Cache, System, Data**) uygulayın.
3. ZIP dosyasını cihaza gönderin ve flaşlayın:
   ```bash
   sha256sum -c lineage-17.1-20261213-UNOFFICIAL-p70.zip.sha256sum
   adb push lineage-17.1-20261213-UNOFFICIAL-p70.zip /sdcard/
   ```
   TWRP ekranından **Install → `lineage-17.1-20261213-UNOFFICIAL-p70.zip`** seçip yükleyin.
4. İsteğe bağlı olarak yalnızca çekirdek/ramdisk güncellemesi için TWRP veya fastboot ile `boot.img` imajını flaşlayabilirsiniz.
5. **Reboot → System** seçin (TWRP çıkışta TWRP App yüklemesini sorarsa **Do Not Install** seçin). İlk açılış 3-5 dakika sürebilir.

---

## İlgili GitHub Depoları

| Bileşen | Depo | Dal (Branch) |
| :--- | :--- | :--- |
| Device Tree | [AliERIS/android_device_lenovo_p70](https://github.com/AliERIS/android_device_lenovo_p70/tree/lineage-17.1) | `lineage-17.1` |
| Hardware (MT6752) | [AliERIS/android_hardware_lenovo_p70](https://github.com/AliERIS/android_hardware_lenovo_p70/tree/lineage-17.1) | `lineage-17.1` |
| Vendor Blobs | [AliERIS/proprietary_vendor_lenovo_p70](https://github.com/AliERIS/proprietary_vendor_lenovo_p70/tree/lineage-17.1) | `lineage-17.1` |
| Kernel (`3.10.108`) | [AliERIS/android_kernel_lenovo_pisety](https://github.com/AliERIS/android_kernel_lenovo_pisety/tree/lineage-17.1) | `lineage-17.1` |

---

## Kaynak Kodundan Derleme Rehberi

### 1. Derleme Konteynerini Hazırlayın

Ubuntu 18.04 tabanlı derleme imajını `Containerfile` ile oluşturun (Docker veya Podman uyumludur):

```bash
podman build -t los16-builder -f Containerfile .
```

### 2. LineageOS 17.1 Kaynak Kodunu İndirin

```bash
mkdir -p los17 && cd los17
repo init -u https://github.com/LineageOS/android.git -b lineage-17.1 --depth=1
mkdir -p .repo/local_manifests
cp ../local_manifests/p70.xml .repo/local_manifests/p70.xml
repo sync -c -j$(nproc) --force-sync --no-clone-bundle --no-tags
```

### 3. Çekirdek ve Framework Yamalarını Uygulayın

LineageOS 17.1 ağaçlarına (`bionic`, `frameworks/av`, `frameworks/native`, `hardware/interfaces`, `hardware/libhardware`, `system/core`, `external/wpa_supplicant_8`, `packages/apps/FMRadio`, `system/bt`, `kernel/lenovo/p70`) gerekli port yamalarını uygulayın:

```bash
bash patches/apply.sh los17
```

> Not: `AliERIS/android_kernel_lenovo_pisety` deposunun `lineage-17.1` dalını doğrudan `local_manifests/p70.xml` üzerinden çekiyorsanız çekirdek yaması (`patches/kernel.patch`) halihazırda uygulanmış durumdadır; `apply.sh` bu durumda çekirdek yamasını otomatik olarak atlar.

### 4. ROM'u Derleyin

Konteyner içinde derlemeyi başlatın:

```bash
./run-in-builder.sh bash -lc "source build/envsetup.sh && lunch lineage_p70-userdebug && mka bacon"
```

Derleme tamamlandığında çıktı dosyaları `los17/out/target/product/p70/` altında üretilir (`lineage-17.1-*-UNOFFICIAL-p70.zip` ve `boot.img`).

---

## Teşekkürler (Credits)

- **LineageOS Project** — LineageOS 17.1 temel kaynak kodu
- **ccsysadmin** — `android_kernel_lenovo_pisety` temel çekirdek ağacı
- **MediaTek MT6752 & Lenovo K3-Note (`aio_otfp`) / P70** açık kaynak geliştirici topluluğu
