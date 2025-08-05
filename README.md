# Rockchip SSI (Shared System Image) device configurations

## 介绍

**SSI是一个概念，并不是一个具体的产品。**该目录是 Rockchip 共享系统镜像的产品配置，可以共享到所有平台使用，相同配置的产品只需要编译一次 SSI, 即可搭配不用的平台，例如: `SSI + RK3562`, `SSI + RK3576`...

**Soong defined SSI**: 这是不同的概念，他是用来定义 system image，可以指定某个产品使用预先定义好的system image, 用于精细化控制system.img中的产物，特点**只会编译定义的组件，未定义的组件不会编译出来。**但编译条件非常严格：只支持`Android.bp`格式， `Android.mk`定义的模块是**找不到**的。具体的示例可以在 `vendor/rockchip/build/ssi`找到。**由于目前的GMS包中还大量使用`Android.mk`，所以在编译GMS时，默认不使用这个SSI。**

**SSI Only SDK**: 仅包含 SSI 相关组件的 SDK，该 SDK 不包含任何 `vendor only`的组件，也就是说，**任何只编译到vendor部分的库或其他文件**都不会出现在这个SDK中，也包括 `uboot, kernel` 这些。

**SSI + GRF 组合 SDK**：在 SSI Only SDK 的模式下，使用 `rkbuild`工具组合成一套 "完整SDK"，实际上是通过软链接的方式，把其他的 vendor 组件链接到 SSI 对应的目录下，使其“看起来像一套完整的 SDK”，具体需要修改哪部分代码可**直接在Android16_SSI_SDK目录下修改**

目前软连接的目录是根据**Android16_SSI_SDK/.repo/manifests/include/rk_modules_repository.xml**定义的模块，当执行命令 `rkbuild_setup `后具体的软连接目录可查看文件 `Android16_SSI_SDK/.symlinks_cache `

## 配置说明

### 以下是两个产品配置示例：

- ssi_16_arm64目录：Regular版本SSI配置

- ssi_16_arm64_go目录：Go版本SSI配置

  两个配置基本上都是复用了通用的配置：

  ```makefile
  DEVICE_IS_64BIT_ONLY := true  # 只支持64 bit

  # Add VNDK support for GRF Vendor API Freeze A14
  PRODUCT_EXTRA_VNDK_VERSIONS := 34 # 开启此选项可以支持 GRF Android 14，去掉则不支持

  # First lunching is A16, api_level is 36
  PRODUCT_SHIPPING_API_LEVEL := 36 # 以 Android 16 过认证的新产品需要配置这里

  PRODUCT_CHARACTERISTICS := tablet # 默认平板，不要修改

  PRODUCT_NAME := ssi_16_arm64      # 产品名称等信息
  PRODUCT_DEVICE := ssi_16_arm64
  PRODUCT_BRAND := rockchip
  PRODUCT_MODEL := SSI 16 on ARM64
  PRODUCT_MANUFACTURER := rockchip

  BUILD_WITH_GOOGLE_MARKET ?= false  # 是否开启 GMS 编译，开启后
  BUILD_WITH_GOOGLE_MARKET_ALL ?= false
  BUILD_WITH_GOOGLE_GMS_EXPRESS ?= false
  BUILD_WITH_EEA ?= false            # EEA 配置
  BUILD_WITH_EEA_TYPE ?= v2_type4c

  include $(wildcard device/rockchip/rockchip_generic/configs/*.mk) # include 所有配置

  # 通用配置
  $(call inherit-product, device/rockchip/rockchip_generic/ssi_16_arm64/device.mk)
  ```


## 适用于 SSI + GRF 的 RKBuild 工具

在SSI的框架下，我们提供了新的编译工具`rkbuild`，主要用于简化这套新模式 SDK 的编译、合并和打包等操作。

 Android16_SSI_SDK工程执行`source build/envsetup.sh`之后，会增加新的编译工具`rkbuild`，可在任何路径下执行

```bash
Android16_SSI_SDK$ source build/envsetup.sh
including device/rockchip/rockchip_generic/vendorsetup.sh

Android16_SSI_SDK$ rkbuild
rkbuild    rkbuild_build    rkbuild_merge    rkbuild_mkupdate    rkbuild_pathmod    rkbuild_reset    rkbuild_setup    rkbuild_status    rkbuild_usage
```

对应的使用说明如下：

```bash
Usage: rkbuild_usage { setup | reset | status | pathmod | build | help }
- setup { -d <kernel_dts> -l <vendor_lunch> -f <build_number> -p <vendor_sdk_path> }
    Setup the Android_VENDOR_SDK software link
- reset
    Reset the Android_VENDOR_SDK software link
- status
    Query the Android_VENDOR_SDK software link status
- pathmod
    Print the source directory corresponding to the module name
    pathmod libfoo[.vendor], libfoo.vendor will look for libfoo in the GRF SDK
- merge
    Merge images from target-files
- mkupdate
    Create update.img
- build { uboot | kernel | ssi | vendor | all }
    - uboot: Build the uboot in Android_VENDOR_SDK
    - kernel: Build the kernel modules in Android_VENDOR_SDK
    - ssi: Build the system SDK
    - vendor: Build the GRF SDK
    - all: Build the uboot & kernel & ssi & vendor, then pack the images to update.img
- help
```

具体使用方法如下：**首次使用，必须先执行rkbuild_setup进行设置**

1.rkbuild_setup: 设置软连接和编译选项，根据提示输入参数(支持携带参数)，生成config.json

```bash
Android16_SSI_SDK$ rkbuild_setup
或
Android16_SSI_SDK$ rkbuild_setup -l {lunch_name} -d {dts_name} -p {Android14_SDK} -f {build_number}

其中参数含义：
    -l  是指定Android14_SDK的lunch选项
    -d  是指定设备kernel的PRODUCT_KERNEL_DTS
    -p  是指定Android14_SDK的绝对路径
    -f  是指定build_number，可以不设置，默认设置为当前年月份
```

```json
Android16_SSI_SDK$ cat config.json
{
  "Android_SYSTEM_SDK": "/home/rockchip/Android16_SSI_SDK$",
  "Android_VENDOR_SDK": "/home/rockchip/Android14_SDK",
  "system_lunch": "ssi_16_arm64-bp2a-userdebug",
  "system_product": "ssi_16_arm64",
  "system_variant": "userdebug",
  "system_release": "bp2a",
  "vendor_lunch": "rk3576_u-userdebug",
  "vendor_product": "rk3576_u",
  "vendor_variant": "userdebug",
  "platform_version": "Android16",
  "product_api_level": "36",
  "build_id": "BP2A.250605.031.A3",
  "super_partition_size": "5872025600",
  "build_with_google_market": "true",
  "build_with_google_gms_express": "true",
  "platform_soc": "rk3576",
  "uboot_config": "rk3576_defconfig gki.config",
  "kernel_config": "gki_defconfig rockchip_gki.config bifrost_gpu_gki.config pcie_wifi.config",
  "kernel_dts": "rk3576s-tablet-v10",
  "clang_version": "clang-r487747c",
  "kernel_path": "/home/rockchip/Android14_SDK/kernel-6.1",
  "build_number": "202506",
  "symlink_cache": "/home/rockchip/Android16_SSI_SDK$/.symlinks_cache",
  "images_dir": "/home/rockchip/Android16_SSI_SDK$/rockdev/Image-rk3576_u"
}
```

2.rkbuild_reset: 删除软连接

```bash
Android16_SSI_SDK$ rkbuild_reset
```

3.rkbuild_status: 查看软连接状态

```bash
Android16_SSI_SDK$ rkbuild_status
```

4.rkbuild_build: 执行编译，支持多模块同时编译

```bash
Android16_SSI_SDK$ rkbuild_build { uboot | kernel | ssi | vendor | all }

其中参数含义：
    - uboot    只编译Android14_SDK的uboot
    - kernel   只编译Android14_SDK的kernel
    - ssi      只编译Android16_SSI_SDK的素材包
    - vendor   只编译Android14_SDK的素材包
    - all      编译uboot kernel ssi vendor并执行rkbuild_merge && rkbuild_mkupdate打包合并生成update.img

若使用`rkbuild_build all`命令编译报错，根据提示信息单独编译`rkbuild_build ssi`或`rkbuild_build vendor`查看具体编译报错信息

rkbuild_build ssi 编译生成素材包`Android16_SSI_SDK/out/dist/ssi_16_arm64-target_files-202506.zip`
rkbuild_build vendor编译生成素材包`Android14_SDK/out/dist/rk3576_u-target_files-202506.zip`
```

5.rkbuild_merge: 打包素材包生成super.img，若要生成`ssi_16_arm64-ota-merged.zip`需要添加参数`ota`

```bash
Android16_SSI_SDK$ rkbuild_merge
或
Android16_SSI_SDK$ rkbuild_merge ota

编译生成：
Android16_SSI_SDK/rockdev/Image-rk3576_u/ssi_16_arm64-target_files-merged.zip
Android16_SSI_SDK/rockdev/Image-rk3576_u/ssi_16_arm64-images-merged-fastboot.zip
Android16_SSI_SDK/rockdev/Image-rk3576_u/ssi_16_arm64-ota-merged.zip
Android16_SSI_SDK/rockdev/Image-rk3576_u/super.img
```

6.rkbuild_mkupdate: 打包生成update.img

```bash
Android16_SSI_SDK$ rkbuild_mkupdate
```

7.其他场景使用说明：如需修改config.json配置文件，可直接vim config.json修改，或重新配置

```bash
Android16_SSI_SDK$ rkbuild_reset && rkbuild_setup
```

8.不同芯片平台兼容：假设RK3576平台完整编译过SSI+GRF固件，编译RK3562平台只需执行，不再编译SSI

```bash
Android16_SSI_SDK$ rkbuild_setup
Android16_SSI_SDK$ rkbuild_build uboot kernel vendor && rkbuild_merge && rkbuild_mkupdate
```

## 固件配置

SSI+GRF组合方式编译GMS固件，只需修改Android16_SSI_SDK下面2个宏，Android14_SDK不需要额外配置

```diff
Android16_SSI_SDK/device/rockchip/rockchip_generic$ git diff ssi_16_arm64/ssi_16_arm64.mk
-BUILD_WITH_GOOGLE_MARKET ?= false
+BUILD_WITH_GOOGLE_MARKET ?= true
 BUILD_WITH_GOOGLE_MARKET_ALL ?= false
-BUILD_WITH_GOOGLE_GMS_EXPRESS ?= false
+BUILD_WITH_GOOGLE_GMS_EXPRESS ?= true
```

编译生成的固件路径为：Android16_SSI_SDK/rockdev/Image-$vendor_product

```bash
Android16_SSI_SDK/rockdev/Image-rk3576_u$ tree
.
├── baseparameter.img
├── boot.img
├── config.cfg
├── dtbo.img
├── init_boot.img
├── MiniLoaderAll.bin
├── misc.img
├── parameter.txt
├── pcba_small_misc.img
├── pcba_whole_misc.img
├── resource.img
├── ssi_16_arm64-images-merged-fastboot.zip    ## fastboot命令可烧写格式的固件包
├── ssi_16_arm64-ota-merged.zip                ## 合并后的OTA升级包，需执行 rkbuild_merge ota
├── ssi_16_arm64-target_files-merged.zip       ## 合并后的素材包
├── super.img
├── uboot.img
├── update.img
├── vbmeta.img
├── vendor_boot-debug.img
└── vendor_boot.img
```

## overlay修改

由于Android14_SDK只会编译 `vendor only`组件，不会编译`framework-res`框架资源文件，因此下面目录的相关修改都需要移到目录`Android14_SDK/vendor/rockchip/common/apps/RockchipOverlayFrameworkRes`

```shell
/device/rockchip/common/overlay                      -->RockchipOverlayFrameworkRes/common
/device/rockchip/common/overlay_go                   -->RockchipOverlayFrameworkRes/common_go
/device/rockchip/common/overlay_brightness           -->RockchipOverlayFrameworkRes/common
/device/rockchip/common/overlay_screenoff            -->RockchipOverlayFrameworkRes/common
/device/rockchip/rk3326/overlay                      -->RockchipOverlayFrameworkRes/rk3326
/device/rockchip/rk3399/overlay                      -->RockchipOverlayFrameworkRes/rk3399
/device/rockchip/rk3399/overlay_screenoff            -->RockchipOverlayFrameworkRes/rk3399
/device/rockchip/rk3562/overlay                      -->RockchipOverlayFrameworkRes/rk3562
/device/rockchip/rk3562/rk3562_ugo/overlay           -->RockchipOverlayFrameworkRes/common_go
/device/rockchip/rk356x/overlay                      -->RockchipOverlayFrameworkRes/rk356x
/device/rockchip/rk356x/rk3566_ugo/overlay           -->RockchipOverlayFrameworkRes/common_go
/device/rockchip/rk3576/overlay                      -->RockchipOverlayFrameworkRes/rk3576
/device/rockchip/rk3588/overlay                      -->RockchipOverlayFrameworkRes/rk3588
```

机器端查询

```shell
ssi_16_arm64:/ $ cmd overlay list android | grep com.rockchip.overlay.framework
[x] com.rockchip.overlay.framework.res.common
[x] com.rockchip.overlay.framework.res.rk3576        ## 根据实际芯片平台编译

ssi_16_arm64:/ $ pm list package -f com.rockchip.overlay.framework.res.common
package:/vendor/overlay/RockchipOverlayFrameworkRes_common.apk=com.rockchip.overlay.framework.res.common

ssi_16_arm64:/ $ pm list package -f com.rockchip.overlay.framework.res.rk3576
package:/vendor/overlay/RockchipOverlayFrameworkRes_rk3576.apk=com.rockchip.overlay.framework.res.rk3576
```
