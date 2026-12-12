# JD-P10 (mssi_t_64_cn_wifi) — 我方改动说明（jd/k105-kernel 分支）

来源：gptgithvb/android_device_alps_mssi_t_64_cn_wifi（原 HEAD 15b68b1，TWRP 12.1 / android-12.1）。
本分支只做「换成我们自己编的内核 + 补齐启动参数」，其余保持原样，便于逐步回退。

## 0. 与原仓库的自洽性核验（本轮实测）

| 项 | 原仓库 | 我实测 | 结论 |
|---|---|---|---|
| prebuilts/kernel md5 | 1b35613bf4473238ff1569736acea5b5 | boot-twrp-ctrl.img 内 kernel 同 md5（10,394,444 B） | 原 TWRP 镜像就是这棵树产出的 |
| prebuilts/dtb.img md5 | 659c0ea00ff7c41ea5f1bc9f3fd8f6c6 | boot-twrp-k105.img 内 dtb 同 md5（108,751 B） | DTB 未变，不需要换 |
| BOARD_KERNEL_BASE | 0x40078000 | 我方镜像 header kernel_addr=0x40080000 | base+默认 kernel_offset 0x8000 一致，**无 gap** |
| BOARD_BOOT_HEADER_VERSION | 2 | 我方镜像 header v2 | 一致 |
| BOARD_KERNEL_PAGESIZE | 2048 | 我方镜像 pagesize 2048 | 一致 |
| BOARD_USES_RECOVERY_AS_BOOT | true | recovery 在 boot 分区 | 一致 |
| BOARD_BOOTIMAGE_PARTITION_SIZE | 33554432 | boot 分区 32 MiB | 一致 |

## 1. 本分支改动（4 处）

1. `prebuilts/kernel` 换成我们自己编的 Image.gz（K105：真 LCM + 触摸坐标 1199x1919 + 180° 翻转）
   md5 `c57189f8307417bb9df2fb1066e4199a`，11,927,623 B。
2. `BOARD_KERNEL_IMAGE_NAME := Image.gz`（原 Image）。prebuilt 路径下只影响命名，mkbootimg 仍直接打包该文件。
3. `BOARD_KERNEL_CMDLINE` 补齐工作镜像实测在用的参数：
   `ramoops.mem_address=0x4d010000 ramoops.mem_size=0xe0000 ramoops.pmsg_size=0x10000 ramoops.console_size=0x40000 console=tty0 legit_boot=1`
   （缺 ramoops 会丢掉重启原因与 console 日志，调试期必须留）
4. `TW_EXTRA_LANGUAGES` 去重（原 143 行 false / 158 行 true 重复赋值），保留 true，并加 `TW_DEFAULT_LANGUAGE := zh_CN`。

## 2. 构建

```bash
repo init -u https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git -b twrp-12.1
repo sync -j16 --force-sync
git clone -b jd/k105-kernel https://github.com/buddydong2008/android_device_alps_mssi_t_64_cn_wifi.git device/alps/mssi_t_64_cn_wifi
. build/envsetup.sh && lunch twrp_mssi_t_64_cn_wifi-eng && mka recoveryimage
```

产物 `out/target/product/mssi_t_64_cn_wifi/boot.img`（≤32 MiB）→ 刷 boot_a：

`adb reboot bootloader; fastboot --set-active=a; fastboot flash boot_a boot.img; fastboot getvar current-slot; fastboot reboot`

（本机已有等价产物：`jd-p10-flash/boot-twrp-k105.img`，md5 17ad297143279144ee99fb632dfb5f31，
就是「原 TWRP ramdisk + 我们的内核」；重新编 TWRP 的目的是为了改 ramdisk 内容而不是换内核。）

## 3. 已知未修项（原样保留，未验证）

- `PLATFORM_SECURITY_PATCH` 重复定义两次（同为 2099-12-31）。
- `TARGET_KERNEL_SOURCE kernel/alps/mssi_t_64_cn_wifi` 指向不存在的源码树；因 `TARGET_FORCE_PREBUILT_KERNEL := true` 才不出错，改 false 前必须先备源码。
- 无 `TW_ROTATION` / `TW_MAX_BRIGHTNESS` / `TW_BRIGHTNESS_PATH`：Recovery 内屏幕旋转与亮度滑杆可能缺失。
- `BOARD_AVB_ENABLE := true` 与实测未签名镜像并存，说明当前引导链未校验（解锁状态），未做冲突处理。
