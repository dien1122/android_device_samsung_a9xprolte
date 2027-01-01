# Device Tree — Samsung Galaxy A9 Pro 2016 (`a9xprolte` / `SM-A910F`)

Khung device tree **standalone** cho **Evolution X Android 13 (Tiramisu)** trên Samsung Galaxy A9 Pro 2016 (`SM-A910F`).

> **Trạng thái:** **WIP / Starter Scaffold** — đây là khung khởi đầu, **chưa thể boot ngay** nếu chưa hoàn thiện các mục `TODO` bên dưới (blob vendor, kích thước phân vùng, file audio/wifi/gps/keylayout, backport kernel 3.10.84, SELinux).

## Lý do dựng dạng standalone (không inherit `gts210vewifi` `msm8976-common`)
Repo `bitra1n/android_device_samsung_msm8976-common` hiện hướng tới máy tính bảng `SM-T813` (`PRODUCT_CHARACTERISTICS := tablet`, màn `2048x1536`, `ro.radio.noril=yes`, `PRODUCT_NO_CAMERA := true`). Với điện thoại `SM-A910F`, dựng standalone giúp tránh xung đột cấu hình tablet nhưng bạn vẫn có thể tham khảo các phần chung của Snapdragon 652 (`MSM8976`) từ repo đó.

## Thông số phần cứng đã đối chiếu từ kernel gốc Samsung (`A910FUBS1CTK1`)
Nguồn tham chiếu: `Akipe/android_kernel_samsung_a9xprolte_SM-A910F_original_samsung` (`main`)

| Thành phần | Giá trị / Driver xác nhận |
| --- | --- |
| SoC / Platform | Qualcomm Snapdragon 652 (`MSM8976` / `msm8952`), GPU `Adreno 510` |
| Kernel | Linux `3.10.84` (`ARCH=arm64`, `Image.gz`, separated `dt.img`) |
| Defconfig | `msm8976_sec_defconfig` + `msm8976_sec_a9xprolte_sea_defconfig` |
| Màn hình | 6.0" FHD `1080x1920` Super AMOLED (`S6E3FA3_AMS598KH01`) |
| Cảm ứng / Phím | `MELFAS MMS449` + phím cảm ứng `TC300K` |
| Sạc / MUIC / Flash | `SM5705` (có AFC fast charging) |
| Vân tay | `VFS7XXX` (Synaptics/Validity trên SPI 4, node `/dev/vfsspi`) |
| NFC | Samsung `SEC_NFC` + `ESE_P3` (không phải NXP PN547) |
| Cảm biến | `CM36655`, `AK09916C`, `BHI`, Hall sensor, `SSC` |
| Audio | `MSM8X16_WCD` + NXP speaker amp + `SAMSUNG_JACK` |
| Wi-Fi | `PRONTO_WLAN` / `PRIMA_WLAN` built-in (WCN36xx, **không** dùng `qca_cld`) |
| Camera | Có `BU24219_OIS` + front EEPROM |
| Pin | `5000 mAh` |

## Checklist hoàn thiện để build & boot Android 13

### 1. Lấy dữ liệu thực tế từ máy SM-A910F (ROM gốc Android 8.0)
Chạy khi máy kết nối ADB (hoặc trong TWRP):
```bash
# Kích thước phân vùng (byte) -> cập nhật BOARD_*_PARTITION_SIZE trong BoardConfig.mk
adb shell "for p in /dev/block/bootdevice/by-name/*; do echo \"\$p \$(blockdev --getsize64 \$p)\"; done"

# Kiểm tra tên phân vùng -> cập nhật rootdir/etc/fstab.qcom
adb shell ls -la /dev/block/bootdevice/by-name

# Dump build.prop -> cập nhật fingerprint/prop trong evolution_a9xprolte.mk, system.prop, vendor.prop
adb pull /system/build.prop stock_build.prop
```

### 2. Trích xuất proprietary blobs -> tạo `vendor/samsung/a9xprolte`
1. Giải nén ROM gốc Android 8.0 của `SM-A910F` (`system.img`, `boot.img`, `modem`/`apnhlos`).
2. Điền đầy đủ đường dẫn thực tế vào `proprietary-files.txt`.
3. Chạy `./extract-files.sh /path/to/a910f_dump` để sinh `vendor/samsung/a9xprolte`.
4. Nếu thiếu symbol khi link blob Oreo trên Android 13, viết shim library (`libshims/`) và khai báo `TARGET_LD_SHIM_LIBS`.

### 3. Bổ sung file cấu hình còn thiếu từ ROM gốc
* `configs/audio/`: `audio_policy_configuration.xml`, `audio_platform_info.xml`, `mixer_paths*.xml`, `audio_effects.xml`
* `configs/wifi/`: `WCNSS_qcom_cfg.ini`, `wpa_supplicant_overlay.conf`, `p2p_supplicant_overlay.conf`
* `configs/gps/`: `gps.conf`, `izat.conf`, `flp.conf`
* `configs/keylayout/`: file `.kl` cho `MELFAS` / `TC300K` / nút Home & Volume
* `rootdir/etc/init.qcom.rc` & `ueventd.qcom.rc`: gộp dịch vụ cần thiết từ ramdisk `boot.img` gốc

### 4. Port & backport Kernel (`kernel/samsung/a9xprolte`)
Đã fork sẵn tại: `dien1122/android_kernel_samsung_a9xprolte_SM-A910F_original_samsung` (nhánh `tiramisu-bringup`, đã trỏ trong `evolution.dependencies`).

**Trạng thái kiểm tra kernel `3.10.84` hiện tại:**
* Đã vá lỗi `multiple definition of 'yylloc'` trong `scripts/dtc/dtc-lexer.*` để build sạch trên Ubuntu 24.04 / host GCC 13 (không cần `HOSTCFLAGS="-fcommon"`).
* Đã build thử thành công: `Image.gz` (`9.0M`), `Image` (`22M`), `msm8976-sec-a9xprolte-sea-r00.dtb` với toolchain `aarch64-linux-android-4.9` (`real-aarch64-linux-android-gcc`).
* Đã có GitHub Actions workflow `.github/workflows/build-kernel.yml` tự build kernel và upload artifact.
* Lưu ý: `./tools/dtbTool` kèm sẵn trong kernel là binary **32-bit x86 (i386)**; khi build ROM, `hardware/samsung/mkbootimg.mk` sẽ dùng `dtbTool` build từ source Android.
* **Đã bật sẵn trong `.config`:** `CGROUPS`, `CGROUP_SCHED`, `CGROUP_FREEZER`, `CGROUP_CPUACCT`, `RESOURCE_COUNTERS`, `NAMESPACES`, `NET_NS`, `SECCOMP`, `ANDROID_BINDER_IPC` (`binder,hwbinder,vndbinder`), `SECURITY_SELINUX`, `ASHMEM`, `ION`, `ANDROID_LOW_MEMORY_KILLER`, `NETFILTER_XT_MATCH_QTAGUID`, `INET_DIAG`, `IP_NF_IPTABLES`, `IP6_NF_IPTABLES`, `ZSMALLOC`.
* **Chưa có trong mã nguồn `3.10.84` (cần backport hoặc patch userspace Android 13):**
  * `memfd_create` (`mm/shmem.c`)
  * `kernel/bpf/` (`CONFIG_BPF_SYSCALL`, `CONFIG_CGROUP_BPF`)
  * `fs/overlayfs` (`CONFIG_OVERLAY_FS`)
  * `CONFIG_PSI`, `CONFIG_ANDROID_BINDERFS`
* **Có trong nguồn nhưng chưa bật trong defconfig:** `CONFIG_F2FS_FS`, `CONFIG_USER_NS`.

### 5. Kiểm tra nhánh Evolution X 13
* Trong `evolution_a9xprolte.mk`, mặc định kế thừa `vendor/lineage/config/common_full_phone.mk` (theo `Evolution-X/manifest` nhánh `tiramisu`).
* Nếu bạn dùng bản archive Evolution X 7.x sử dụng `vendor/aosp`, đổi dòng đó sang `vendor/aosp/config/common_full_phone.mk`.
* Khai báo đủ các HAL trong `device.mk` và `manifest.xml` (camera, graphics, gnss, sensors, fingerprint VFS7XXX, NFC SEC_NFC, radio DSDS, wifi).

### 6. Build (yêu cầu máy/VPS ≥ 300 GB trống, ≥ 16–32 GB RAM)
```bash
source build/envsetup.sh
lunch evolution_a9xprolte-userdebug
m evolution -j$(nproc --all)
```
*(Nếu dùng manifest LineageOS thuần, đổi thành `m bacon`.)*

## Đưa lên GitHub
```bash
cd android_device_samsung_a9xprolte
git remote add origin https://github.com/<USERNAME>/android_device_samsung_a9xprolte.git
git branch -M tiramisu
git push -u origin tiramisu
```
*(Đổi `<USERNAME>` thành tài khoản GitHub của bạn, ví dụ `dien1122`, sau khi đã tạo repo trống `android_device_samsung_a9xprolte` trên GitHub.)*
