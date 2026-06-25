#!/bin/bash
CONFIG_FILE="$(pwd)/config.json"
RK_MODULES_PATHS=()

# For clean env use
export RKBUILD_HOME="$HOME"
export RKBUILD_USER="$USER"
export RKBUILD_LOGNAME="$LOGNAME"
export RKBUILD_TERM="${TERM:-xterm-256color}"
export RKBUILD_SHELL="${SHELL:-/bin/bash}"

BUILD_VERSION="RKR3"

SOFTWARE_LINK_INCLUDE_LISTS=(
    "device/rockchip/common"
    "RKTools"
)
SOFTWARE_LINK_EXCLUDE_LISTS=(
    "vendor/rockchip/common"
    "vendor/rockchip/common/vpu"
    "vendor/rockchip/hardware"
)

RKBUILD_JQ="$(pwd)/vendor/rockchip/prebuilts/third_party/jq/jq"

# Generic tools
_rkbuild_log_info()  { echo -e "\033[0;32m[INFO] $*\033[0m"; }
_rkbuild_log_warn()  { echo -e "\033[0;33m[WARN] $*\033[0m"; }
_rkbuild_log_error() { echo -e "\033[0;31m[ERROR] $*\033[0m"; }

_rkbuild_check_deps() {
  command -v $RKBUILD_JQ >/dev/null 2>&1 || { _rkbuild_log_error "❌ 需要安装 jq"; return 1; }
}

_rkbuild_save_config() {
    _rkbuild_check_deps
    local key=$1
    local value=$2
    if [[ -f $CONFIG_FILE ]]; then
        $RKBUILD_JQ --arg k "$key" --arg v "$value" '.[$k] = $v' $CONFIG_FILE > tmp.$$.json && mv tmp.$$.json $CONFIG_FILE
    else
        $RKBUILD_JQ -n --arg k "$key" --arg v "$value" '{($k): $v}' > $CONFIG_FILE
    fi
}

_rkbuild_load_config() {
    _rkbuild_check_deps
    local key=$1
    if [[ -f $CONFIG_FILE ]]; then
        $RKBUILD_JQ -r --arg k "$key" '.[$k] // empty' $CONFIG_FILE
    else
        echo ""
    fi
}

_rkbuild_create_dir() {
  if [ ! -d $1 ]; then
    mkdir -p $1
  fi
}

_rkbuild_clean_file() {
    if [ -f $1 ]; then
        echo "cleaning file $1"
        rm -rf $1
    fi
    if [ -d $1 ] && [ "$1" != "/" ]; then
        echo "cleaning dir $1"
        rm -rf $1
    fi
}

_rkbuild_mandatory_list() {
    local relative_path=$1
    shift
    local list=("$@")
    for item in "${list[@]}"; do
        if [[ "$relative_path" == "$item" ]]; then
            return 0
        fi
    done
    return 1
}

_rkbuild_check_file_exists() {
    local file="$1"

    if [[ ! -f "$file" ]]; then
        _rkbuild_log_error "❌ Missing file: $file"
        return 1
    fi

    return 0
}

_rkbuild_wait_pid_check_fail() {
    local pid_var="$1"
    local status_var="$2"
    local name="$3"

    if [[ -n "${!pid_var}" ]]; then
        wait "${!pid_var}"
        eval "$status_var=\$?"
    else
        eval "$status_var=0"
    fi

    if [[ ${!status_var} -ne 0 ]]; then
        _rkbuild_log_error "$name build failed! exiting..."
        return 1
    fi
}

function rkbuild_usage() {
    echo "Usage: $0 { setup | reset | status | pathmod | build | help }"
    echo "- setup { -d <kernel_dts> -l <vendor_lunch> -f <build_number> -p <vendor_sdk_path> -j <build_thread> }"
    echo "    Setup the Android_VENDOR_SDK software link"
    echo "- reset"
    echo "    Reset the Android_VENDOR_SDK software link"
    echo "- status"
    echo "    Query the Android_VENDOR_SDK software link status"
    echo "- pathmod"
    echo "    Print the source directory corresponding to the module name"
    echo "    pathmod libfoo[.vendor], libfoo.vendor will look for libfoo in the GRF SDK"
    echo "- merge"
    echo "    Merge images from target-files"
    echo "- mkupdate"
    echo "    Create update.img"
    echo "- build { uboot | kernel | ssi | vendor | all }"
    echo "    - uboot: Build the uboot in Android_VENDOR_SDK"
    echo "    - kernel: Build the kernel modules in Android_VENDOR_SDK"
    echo "    - ssi: Build the system SDK"
    echo "    - vendor: Build the GRF SDK"
    echo "    - all: Build the uboot & kernel & ssi & vendor, then pack the images to update.img"
    echo "- mkbts"
    echo "    Package BTS images into a zip"
    echo "- mkrelease"
    echo "    Package release zip with sha256 checksum (STUB_PATH/IMAGE/{RELEASE_NAME}.zip)"
    echo "- help"
    echo ""
}

# These tools should be inject to vnd env
INJECT_FUNCS=(_rkbuild_log_info _rkbuild_log_error _rkbuild_log_warn \
    _rkbuild_check_deps _rkbuild_save_config _rkbuild_load_config \
    _rkbuild_create_dir _rkbuild_clean_file _rkbuild_check_file_exists)

function _rkbuild_run_in_vnd() {
    local funcs_def
    local script
    funcs_def="$(declare -f "${INJECT_FUNCS[@]}")"
    script="$(cat)"
    env -i \
        HOME="$RKBUILD_HOME" USER="$RKBUILD_USER" LOGNAME="$RKBUILD_LOGNAME" \
        TERM="$RKBUILD_TERM" SHELL="$RKBUILD_SHELL" \
        RKBUILD_JQ="$RKBUILD_JQ" \
        MAKEFLAGS="-j$(_rkbuild_load_config build_thread)" \
        CONFIG_FILE="$CONFIG_FILE" \
        BUILD_NUMBER="$BUILD_NUMBER" \
        bash --login -c "
set +v
set +x
# Inject funcs
$funcs_def
# Real command
$script
"
    return $?
}

_rkbuild_export_grf_env() {
    _rkbuild_check_file_exists "$CONFIG_FILE"

    local build_number=$(_rkbuild_load_config "build_number")
    local product_api_level=$(_rkbuild_load_config "product_api_level")
    local super_partition_size=$(_rkbuild_load_config "super_partition_size")
    local build_with_google_market=$(_rkbuild_load_config "build_with_google_market")
    local build_with_google_gms_express=$(_rkbuild_load_config "build_with_google_gms_express")
    local vendor_product=$(_rkbuild_load_config "vendor_product")

    cat <<EOF
export BUILD_NUMBER=$build_number
export PRODUCT_BUILDING_GRF=true
export PRODUCT_KERNEL_ARCH=arm64
export BOARD_AVB_ENABLE_OVERRIDE=true
export BOARD_USES_AB_IMAGE=true
export BOARD_BUILD_GKI_OVERRIDE=false
export PRODUCT_SHIPPING_API_LEVEL_OVERRIDE=$product_api_level
export BOARD_SUPER_PARTITION_SIZE_OVERRIDE=$super_partition_size
export BUILD_WITH_GOOGLE_MARKET_OVERRIDE=$build_with_google_market
export BUILD_WITH_GOOGLE_GMS_EXPRESS_OVERRIDE=$build_with_google_gms_express
export BOARD_ROCKCHIP_VEHICLE=false
export PRODUCT_ASUS_NAME=$vendor_product
EOF
}

_check_build_envsetup() {
    if [[ -z "$ANDROID_BUILD_TOP" ]]; then
        _rkbuild_log_error "Please setup the environment for your product first, such as:"
        _rkbuild_log_warn "source build/envsetup.sh"
        _rkbuild_log_warn "lunch ssi_16_arm64-bp2a-user"
        return 1
    fi
}

_rkbuild_parse_rk_modules_paths() {
    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local xml_file="$Android_SYSTEM_SDK/.repo/manifests/include/rk_modules_repository.xml"

    _rkbuild_check_file_exists "$xml_file" || return 1

    echo "📄 正在解析模块路径: $xml_file"
    local unsorted_paths=()
    while IFS= read -r line; do
        if [[ "$line" =~ path=\"([^\"]+)\" ]]; then
            unsorted_paths+=("${BASH_REMATCH[1]}")
        fi
    done < "$xml_file"

    IFS=$'\n' sorted_paths=($(printf "%s\n" "${unsorted_paths[@]}" | sort))
    unset IFS

    RK_MODULES_PATHS=("${sorted_paths[@]}")
}

_rkbuild_setup_symlinks() {
    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local Android_VENDOR_SDK=$(_rkbuild_load_config "Android_VENDOR_SDK")
    local SYMLINK_CACHE_FILE=$(_rkbuild_load_config "symlink_cache")

    echo -n > "$SYMLINK_CACHE_FILE"
    _rkbuild_log_warn "软链接缓存文件将保存在: $SYMLINK_CACHE_FILE"

    local all_paths=("${SOFTWARE_LINK_INCLUDE_LISTS[@]}" "${RK_MODULES_PATHS[@]}")
    for relative_path in "${all_paths[@]}"; do
        for excluded in "${SOFTWARE_LINK_EXCLUDE_LISTS[@]}"; do
            if [[ "$relative_path" == "$excluded" ]]; then
                echo "🚫 跳过黑名单路径: $relative_path"
                continue 2
            fi
        done

        local link_name="$Android_SYSTEM_SDK/$relative_path"
        local target="$Android_VENDOR_SDK/$relative_path"

        if [[ "$link_name" == "$target" ]]; then
            echo "🚫 跳过自身链接: $link_name == $target"
            continue
        fi

        if [[ ! -d "$target" ]]; then
            echo "⚠️ 跳过不存在的目标目录: $target"
            continue
        fi

        if [[ -L "$link_name" ]]; then
            rm -f "$link_name"
            _rkbuild_log_info "🔄 删除已存在的软链接: $link_name"
        elif [[ -e "$link_name" ]]; then
            if _rkbuild_mandatory_list "$relative_path" "${SOFTWARE_LINK_INCLUDE_LISTS[@]}"; then
                _rkbuild_log_warn "⚠️ 目标已存在但不是软链接，白名单路径强制替换为软链接: $link_name"
                rm -rf "$link_name"
            else
                _rkbuild_log_warn "⚠️ 目标已存在但不是软链接，请检查是否有本地修改未提交: $link_name"
                continue
            fi
        fi

        mkdir -p "$(dirname "$link_name")"
        ln -sfn "$target" "$link_name"
        # echo "✅ 已创建软链接: $link_name -> $target"

        local skip_cache=0
        for excluded in "${SOFTWARE_LINK_EXCLUDE_LISTS[@]}"; do
            if [[ "$relative_path" == "$excluded" ]]; then
                skip_cache=1
                break
            fi
        done

        [[ "$skip_cache" -eq 0 ]] && echo "$relative_path" >> "$SYMLINK_CACHE_FILE"
    done
}

function rkbuild_reset() {
    _rkbuild_log_warn "remove $CONFIG_FILE and software_link"

    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local SYMLINK_CACHE_FILE=$(_rkbuild_load_config "symlink_cache")

    _rkbuild_check_file_exists "$SYMLINK_CACHE_FILE" || return 1

    while IFS= read -r relative_path; do
        local link_name="$Android_SYSTEM_SDK/$relative_path"
        if [[ -L "$link_name" ]]; then
            rm -f "$link_name"
            _rkbuild_log_info "🔄 删除已存在的软链接: $link_name"
        elif [[ -e "$link_name" ]]; then
            _rkbuild_log_warn "⚠️ 目标已存在但不是软链接，请检查是否有本地修改未提交: $link_name"
        fi
    done < "$SYMLINK_CACHE_FILE"

    rm -f "$SYMLINK_CACHE_FILE"
    rm -f "$CONFIG_FILE"
}

function rkbuild_status() {
    _rkbuild_log_warn "📦 当前软链接状态:"
    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local SYMLINK_CACHE_FILE=$(_rkbuild_load_config "symlink_cache")

    _rkbuild_check_file_exists "$SYMLINK_CACHE_FILE" || return 1

    while IFS= read -r relative_path; do
        local link_name="$Android_SYSTEM_SDK/$relative_path"
        if [[ -L "$link_name" ]]; then
            echo "🔗 $link_name -> $(readlink "$link_name")"
        fi
    done < "$SYMLINK_CACHE_FILE"
}

function _rkbuild_pathmod_vendor() {
    local Android_VENDOR_SDK=$(_rkbuild_load_config "Android_VENDOR_SDK")
    local vendor_lunch=$(_rkbuild_load_config "vendor_lunch")

    local input=$1
    _rkbuild_log_info "[$input] in GRF:"

    _rkbuild_run_in_vnd <<EOF
    pushd $Android_VENDOR_SDK > /dev/null
    source build/envsetup.sh > /dev/null
    lunch $vendor_lunch > /dev/null
    pathmod $input
    popd > /dev/null
EOF
}

function rkbuild_pathmod() {
    _check_build_envsetup || return 1

    local input="$1"

    if [[ ! -f "$CONFIG_FILE" ]]; then
        _rkbuild_log_info "[$input] in SDK:"
        pathmod "$input"
    else
        if [[ "$input" == *.vendor ]]; then
            local base="${input%.vendor}"
            _rkbuild_pathmod_vendor "$base"
        else
            _rkbuild_log_info "[$input] in SDK:"
            pathmod "$input"
            #_rkbuild_pathmod_vendor "$input"
        fi
    fi
}

function rkbuild_setup() {
    _check_build_envsetup || return 1

    local kernel_dts=""
    local vendor_lunch=""
    local build_number=""
    local build_thread="16"
    local sdk_path=""
    local image_patchs="0"

    if [[ $# -eq 0 ]]; then
        _rkbuild_log_warn "rkbuild_setup -d <kernel_dts> -l <vendor_lunch> -f <build_number> -p <vendor_sdk_path> -j <build_thread>"
        read -e -p "按格式输入参数或回车根据提示输入: " command_args
        if [[ -n "$command_args" ]]; then
            command_args="${command_args#rkbuild_setup }"
            eval "set -- $command_args"
        fi
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -d|--dts)
                kernel_dts="$2"
                shift 2
                ;;
            -l|--lunch)
                vendor_lunch="$2"
                shift 2
                ;;
            -f|--fingerprint)
                build_number="$2"
                shift 2
                ;;
            -j|--job)
                build_thread="$2"
                shift 2
                ;;
            -p|--path)
                sdk_path="$2"
                shift 2
                ;;
            -i|--image_patchs)
                image_patchs="$2"
                shift 2
                ;;
            *)
                _rkbuild_log_error "未知参数: $1"
                return 1
                ;;
        esac
    done

    if [[ -z "$sdk_path" ]]; then
        printf "请输入Android_VENDOR_SDK的目录(例如: /home/hcq/4_Android14_0409): "
        read -e sdk_path
    fi

    # 去除末尾所有的斜杠
    sdk_path="${sdk_path%/}"

    if [[ ! -d "$sdk_path" ]]; then
        _rkbuild_log_error "Android_VENDOR_SDK路径=$sdk_path 不存在或不是目录"
        return 1
    fi

    if [[ -z "$vendor_lunch" ]]; then
        pushd "$sdk_path" > /dev/null || return 1
        if [[ -f build/envsetup.sh ]]; then
            source build/envsetup.sh
            _rkbuild_log_warn "Android_VENDOR_SDK 可选 lunch 项目如下: "
            print_lunch_menu
        else
            _rkbuild_log_error "错误：未找到 $sdk_path/build/envsetup.sh"
            popd > /dev/null
            return 1
        fi
        popd > /dev/null

        printf "请输入Android_VENDOR_SDK的lunch选项(例如: rk3588_u-user): "
        read -e vendor_lunch
        if [[ -z "$vendor_lunch" ]]; then
            _rkbuild_log_error "Please input vendor_lunch"
            return 1
        fi
    fi

    if [[ -z "$build_number" ]]; then
        build_number=$(date +"%Y%m")
    fi

    if [[ -f $CONFIG_FILE ]]; then
        rm -f "$CONFIG_FILE"
    fi

    _rkbuild_save_config "Android_SYSTEM_SDK" "$ANDROID_BUILD_TOP"
    _rkbuild_save_config "Android_VENDOR_SDK" "$sdk_path"
    _rkbuild_save_config "image_patchs" "$image_patchs"

    local system_product=$(get_build_var TARGET_PRODUCT)
    local system_variant=$(get_build_var TARGET_BUILD_VARIANT)
    local system_release=$TARGET_RELEASE
    local platform_version=$(get_build_var PLATFORM_VERSION)
    local product_api_level=$(get_build_var PRODUCT_SHIPPING_API_LEVEL)
    local build_id=$(get_build_var BUILD_ID)
    local super_partition_size=$(get_build_var BOARD_SUPER_PARTITION_SIZE)
    local build_with_google_market=$(get_build_var BUILD_WITH_GOOGLE_MARKET)
    local build_with_google_gms_express=$(get_build_var BUILD_WITH_GOOGLE_GMS_EXPRESS)

    local product_brand=$(get_build_var PRODUCT_BRAND)
    local target_device=$(get_build_var TARGET_DEVICE)
    local build_version_tags=$(get_build_var BUILD_VERSION_TAGS)
    local build_fingerprint="${product_brand}/${system_product}/${target_device}:${platform_version}/${build_id}/${build_number}:${system_variant}/${build_version_tags}"
    local bts_zip_file_name="${product_brand}~${system_product}~${target_device}~${platform_version}~${build_id}~${build_number}~${system_variant}~${build_version_tags}"

    if [[ -z $system_product || -z $system_variant ]]; then
        _rkbuild_log_error "Please setup the environment for your product first, such as:"
        _rkbuild_log_warn "source build/envsetup.sh"
        _rkbuild_log_warn "lunch ssi_16_arm64-bp2a-user"
        return 1
    fi

    if [[ $system_variant != ${vendor_lunch##*-} ]]; then
        _rkbuild_log_error "Android_SYSTEM_SDK 和 Android_VENDOR_SDK 的 variant 不一致: '$system_variant' vs '${vendor_lunch##*-}'"
        _rkbuild_log_warn "👉 请确保两者均为 user/userdebug/eng 中的相同项"
        return 1
    fi

    _rkbuild_save_config "system_lunch" "$system_product-$system_release-$system_variant"
    _rkbuild_save_config "system_product" "$system_product"
    _rkbuild_save_config "system_variant" "$system_variant"
    _rkbuild_save_config "system_release" "$system_release"
    _rkbuild_save_config "vendor_lunch" "$vendor_lunch"
    _rkbuild_save_config "vendor_product" "${vendor_lunch%%-*}"
    _rkbuild_save_config "vendor_variant" "${vendor_lunch##*-}"
    _rkbuild_save_config "platform_version" "Android$platform_version"
    _rkbuild_save_config "product_api_level" "$product_api_level"
    _rkbuild_save_config "build_id" "$build_id"
    _rkbuild_save_config "super_partition_size" "$super_partition_size"
    _rkbuild_save_config "build_with_google_market" "$build_with_google_market"
    _rkbuild_save_config "build_with_google_gms_express" "$build_with_google_gms_express"
    _rkbuild_save_config "build_fingerprint" "$build_fingerprint"
    _rkbuild_save_config "bts_zip_file_name" "$bts_zip_file_name"

    _rkbuild_run_in_vnd <<EOF
    pushd $sdk_path
    source build/envsetup.sh
    lunch $vendor_lunch
    $(_rkbuild_export_grf_env)
    setup_vendor() {
    local platform_soc=\$(get_build_var TARGET_BOARD_PLATFORM)
    local uboot_config=\$(get_build_var PRODUCT_UBOOT_CONFIG)
    local kernel_config=\$(get_build_var PRODUCT_KERNEL_CONFIG)
    local kernel_dts=\$(get_build_var PRODUCT_KERNEL_DTS)
    local clang_version=\$(grep -rn clang- build.sh | grep -o 'clang-[^/]*')
    local kernel_path=\$(get_build_var PRODUCT_KERNEL_PATH)

    if [[ $vendor_lunch =~ "PX30" ]]; then
        platform_soc="px30"
    fi
   _rkbuild_save_config "platform_soc" "\$platform_soc"
   _rkbuild_save_config "uboot_config" "\$uboot_config"
   _rkbuild_save_config "kernel_config" "\$kernel_config"
   _rkbuild_save_config "kernel_dts" "\$kernel_dts"
   _rkbuild_save_config "clang_version" "\$clang_version"
   _rkbuild_save_config "kernel_path" "$sdk_path/\$kernel_path"
   }

   setup_vendor
   popd
EOF

    local current_dts=$(_rkbuild_load_config "kernel_dts")
    if [[ -z "$kernel_dts" ]]; then
        printf "当前 PRODUCT_KERNEL_DTS=$current_dts, 若需要修改DTS请输入, 回车将使用默认值: "
        read -e kernel_dts
    fi
    if [[ -n "$kernel_dts" && "$kernel_dts" != "$current_dts" ]]; then
        _rkbuild_save_config "kernel_dts" "$kernel_dts"
    fi

    _rkbuild_save_config "build_number" "$build_number"
    _rkbuild_save_config "build_thread" "$build_thread"
    _rkbuild_save_config "symlink_cache" "$(_rkbuild_load_config "Android_SYSTEM_SDK")/.symlinks_cache"
    _rkbuild_save_config "images_dir" "$(_rkbuild_load_config "Android_SYSTEM_SDK")/rockdev/Image-${vendor_lunch%%-*}"

    _rkbuild_parse_rk_modules_paths
    _rkbuild_setup_symlinks

    cat "$CONFIG_FILE"
}

function rkbuild_merge() {
    _check_build_envsetup || return 1
    _rkbuild_check_file_exists "$CONFIG_FILE"

    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local Android_VENDOR_SDK=$(_rkbuild_load_config "Android_VENDOR_SDK")
    local system_product=$(_rkbuild_load_config "system_product")
    local vendor_product=$(_rkbuild_load_config "vendor_product")
    local build_number=$(_rkbuild_load_config "build_number")
    local IMAGES_DIR=$(_rkbuild_load_config "images_dir")

    _rkbuild_log_warn "Starting merge images"

    _rkbuild_check_file_exists "$Android_SYSTEM_SDK/out/dist/$system_product-target_files-$build_number.zip" || return 1
    _rkbuild_check_file_exists "$Android_VENDOR_SDK/out/dist/$vendor_product-target_files-$build_number.zip" || return 1

    local MERGE_CMD=(
        out/host/linux-x86/bin/merge_target_files \
            --framework-target-files "$Android_SYSTEM_SDK/out/dist/$system_product-target_files-$build_number.zip" \
            --vendor-target-files "$Android_VENDOR_SDK/out/dist/$vendor_product-target_files-$build_number.zip" \
            --output-target-files "$IMAGES_DIR/$system_product-target_files-merged.zip" \
            --output-img "$IMAGES_DIR/$system_product-images-merged-fastboot.zip" \
            --allow-duplicate-apkapex-keys -v \
            --rebuild-sepolicy \
            --output-super "$IMAGES_DIR/super.img"
    )

    if [[ "$1" == "ota" ]]; then
        MERGE_CMD+=(
            --output-ota "$IMAGES_DIR/$system_product-ota-merged.zip"
        )
    fi

    "${MERGE_CMD[@]}"

    if [[ $? -eq 0 ]]; then
        _rkbuild_log_info "Merge finished successfully in [$1] mode"
    else
        _rkbuild_log_error "Merge failed in [$1] mode"
        return 1
    fi
}

function rkbuild_mkupdate() {
    _rkbuild_check_file_exists "$CONFIG_FILE"

    local platform_soc=$(_rkbuild_load_config "platform_soc")
    local system_product=$(_rkbuild_load_config "system_product")
    local IMAGES_DIR=$(_rkbuild_load_config "images_dir")
    local IMAGE_PATCHS=$(_rkbuild_load_config "image_patchs")
    local PACK_TOOL_DIR=RKTools/linux/Linux_Pack_Firmware
    local PROGRAM_IMAGE_TOOLS=RKTools/linux/programming_image_tool/programmer_image_tool_v1.2_linux
    local Android_VENDOR_SDK=$(_rkbuild_load_config "Android_VENDOR_SDK")
    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local vendor_lunch=$(_rkbuild_load_config "vendor_lunch")
    local vendor_product=$(_rkbuild_load_config "vendor_product")
    local kernel_dts=$(_rkbuild_load_config "kernel_dts")

    _rkbuild_log_warn "Starting pack update.img"

    local fb_zip_file="$IMAGES_DIR/$system_product-images-merged-fastboot.zip"
    _rkbuild_check_file_exists "$fb_zip_file" || return 1

    skip_files=("uboot.img" "resource.img")
    if unzip -l "$fb_zip_file" | grep -q "super_empty\.img"; then
        skip_files+=(
            "cache.img" "odm.img" "odm_dlkm.img" "product.img" "pvmfw.img" "super_empty.img"
            "system.img" "system_dlkm.img" "system_ext.img" "vendor.img" "vendor_dlkm.img"
        )
    fi

    if [ ${#skip_files[@]} -ne 0 ]; then
        _rkbuild_log_warn "super_empty.img found. Skipping specified image files."
        unzip -o "$fb_zip_file" "*.img" -x "${skip_files[@]}" -d $IMAGES_DIR
    else
        _rkbuild_log_warn "super_empty.img not found. Extracting all .img files."
        unzip -o "$fb_zip_file" "*.img" -d $IMAGES_DIR
    fi

    # Copy GRF images from SSI out that are not included in merged fastboot zip
    local _sdk_root; _sdk_root="$(dirname "$(dirname "$IMAGES_DIR")")";
    local ssi_out="${_sdk_root}/out/target/product/${system_product}"
    for img in init_boot.img vendor_boot.img vendor_boot-debug.img; do
        if [[ -f "$ssi_out/$img" ]]; then
            _rkbuild_log_info "Copying $img from SSI out"
            cp -af "$ssi_out/$img" "$IMAGES_DIR/"
        else
            _rkbuild_log_warn "Missing $img in SSI out: $ssi_out/$img"
        fi
    done

    _rkbuild_create_dir $PACK_TOOL_DIR/rockdev/Image/
    cp -af $IMAGES_DIR/* $PACK_TOOL_DIR/rockdev/Image/
    cd $PACK_TOOL_DIR/rockdev && ./mkupdate.sh $platform_soc Image && cd -
    cp -f $PACK_TOOL_DIR/rockdev/update.img $PROGRAM_IMAGE_TOOLS/
    mv -f $PACK_TOOL_DIR/rockdev/update.img $IMAGES_DIR/
    echo "Create mmc full image..."
    cd $PROGRAM_IMAGE_TOOLS && ./programmer_image_tool -i update.img -t emmc && cd -
    mv -f $PROGRAM_IMAGE_TOOLS/out_image.img $IMAGES_DIR/mmc-raw.img
    rm -f $PROGRAM_IMAGE_TOOLS/update.img
    rm -rf $PACK_TOOL_DIR/rockdev/Image

    if [ $IMAGE_PATCHS -ne 0 ]; then
        _rkbuild_run_in_vnd << EOF
        pushd $Android_VENDOR_SDK
        source build/envsetup.sh
        lunch $vendor_lunch
        $(_rkbuild_export_grf_env)
        cp -rf $IMAGES_DIR/*  $Android_VENDOR_SDK/rockdev/Image-$vendor_product/
        ./build.sh -p -d $kernel_dts -V $BUILD_VERSION
        popd
EOF
    fi
}

function rkbuild_mkbts() {
    local IMAGES_DIR=$(_rkbuild_load_config "images_dir")
    local bts_zip_file_name=$(_rkbuild_load_config "bts_zip_file_name")

    local bts_images=("boot.img" "dtbo.img" "init_boot.img" "misc.img" "super.img" "vbmeta.img" "vendor_boot.img" "vendor_boot-debug.img")

    if [[ -z "$IMAGES_DIR" || ! -d "$IMAGES_DIR" ]]; then
        _rkbuild_log_error "Image directory not found or not set: $IMAGES_DIR"
        return 1
    fi

    pushd "$IMAGES_DIR" > /dev/null
    rm -rf "${bts_zip_file_name}.zip" && mkdir -p "${bts_zip_file_name}"

    local missing_images=()
    for img in "${bts_images[@]}"; do
        if [[ -f "$img" ]]; then
            cp "$img" "$bts_zip_file_name/"
        else
            _rkbuild_log_warn "Missing image: $img"
            missing_images+=("$img")
        fi
    done

    if [[ ${#missing_images[@]} -ne 0 ]]; then
        _rkbuild_log_error "Some images are missing: ${missing_images[*]}"
        rm -rf "$bts_zip_file_name"
        popd > /dev/null
        return 1
    fi

    zip -rq "${bts_zip_file_name}.zip" "$bts_zip_file_name"

    if [[ $? -eq 0 ]]; then
        _rkbuild_log_info "✅ BTS images packaged and zipped at: ${IMAGES_DIR}/${bts_zip_file_name}.zip"
        rm -rf "$bts_zip_file_name"
    else
        _rkbuild_log_error "❌ Failed to create zip: ${IMAGES_DIR}/${bts_zip_file_name}.zip"
        popd > /dev/null
        return 1
    fi

    popd > /dev/null
}

function rkbuild_mkrelease() {
    local IMAGES_DIR=$(_rkbuild_load_config "images_dir")
    local vendor_product=$(_rkbuild_load_config "vendor_product")
    local build_number=$(_rkbuild_load_config "build_number")
    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local system_product=$(_rkbuild_load_config "system_product")

    if [[ -z "$IMAGES_DIR" || ! -d "$IMAGES_DIR" ]]; then
        _rkbuild_log_error "Image directory not found or not set: $IMAGES_DIR"
        return 1
    fi

    local build_date=$(date +"%Y%m%d")
    local RELEASE_NAME="${vendor_product}-Android16$([[ -n "$build_number" && ! "$build_number" =~ ^[0-9]{6}$ ]] && echo "-v${build_number}")-${build_date}"
    local STUB_PATH="$(dirname "$(dirname "$IMAGES_DIR")")/IMAGE/$RELEASE_NAME"

    _rkbuild_log_warn "Creating release: $RELEASE_NAME"
    _rkbuild_log_warn "STUB_PATH: $STUB_PATH"

    # Create stub directories
    mkdir -p "$STUB_PATH"
    mkdir -p "$STUB_PATH/IMAGES"

    # Copy all images to STUB_PATH/IMAGES/
    find "$IMAGES_DIR" -maxdepth 1 -type f ! -name "*${system_product}*" -exec cp -af {} "$STUB_PATH/IMAGES/" \;

    # Rename mmc-raw.img to RELEASE_NAME.img and zip it
    if [[ -f "$STUB_PATH/IMAGES/mmc-raw.img" ]]; then
        mv "$STUB_PATH/IMAGES/mmc-raw.img" "$STUB_PATH/${RELEASE_NAME}.img"
        pushd "$STUB_PATH" > /dev/null
        zip -r "${RELEASE_NAME}.zip" "${RELEASE_NAME}.img"
        sha256sum "${RELEASE_NAME}.zip" > "${RELEASE_NAME}.zip.sha256sum"
        rm "${RELEASE_NAME}.img"
        popd > /dev/null
        _rkbuild_log_info "✅ Release packaged at: ${STUB_PATH}/${RELEASE_NAME}.zip"
        _rkbuild_log_info "✅ SHA256: ${STUB_PATH}/${RELEASE_NAME}.zip.sha256sum"
    else
        _rkbuild_log_error "❌ mmc-raw.img not found in $IMAGES_DIR, please run rkbuild mkupdate first"
        return 1
    fi
}

function rkbuild_build() {
    _check_build_envsetup || return 1
    _rkbuild_check_file_exists "$CONFIG_FILE"
    _rkbuild_log_warn "Starting rkbuild_build..."
    if [[ $# -eq 0 ]]; then
        _rkbuild_log_warn "请选择要编译的组件(用空格分隔，支持多选):"
        echo "1) uboot"
        echo "2) kernel"
        echo "3) ssi"
        echo "4) vendor"
        echo "5) all"
        read -p "请输入编译组件的编号或字符串(例如: 1 或 uboot): " input

        declare -a components=()
        for choice in $input; do
            case "$choice" in
                1|uboot) components+=("uboot") ;;
                2|kernel) components+=("kernel") ;;
                3|ssi) components+=("ssi") ;;
                4|vendor) components+=("vendor") ;;
                5|all) components=("all"); break ;;
                *) _rkbuild_log_error "⚠️ 无效选项: $choice"; ;;
            esac
        done

        if [[ ${#components[@]} -eq 0 ]]; then
            _rkbuild_log_error "❌ 未选择有效编译组件，退出"
            return 1
        fi

        set -- "${components[@]}"
    fi

    local Android_SYSTEM_SDK=$(_rkbuild_load_config "Android_SYSTEM_SDK")
    local Android_VENDOR_SDK=$(_rkbuild_load_config "Android_VENDOR_SDK")
    local system_lunch=$(_rkbuild_load_config "system_lunch")
    local vendor_lunch=$(_rkbuild_load_config "vendor_lunch")
    local system_product=$(_rkbuild_load_config "system_product")
    local vendor_product=$(_rkbuild_load_config "vendor_product")
    local platform_soc=$(_rkbuild_load_config "platform_soc")
    local uboot_config=$(_rkbuild_load_config "uboot_config")
    local kernel_config=$(_rkbuild_load_config "kernel_config")
    local kernel_dts=$(_rkbuild_load_config "kernel_dts")
    local kernel_path=$(_rkbuild_load_config "kernel_path")
    local build_number=$(_rkbuild_load_config "build_number")
    local build_thread=$(_rkbuild_load_config "build_thread")
    local IMAGES_DIR=$(_rkbuild_load_config "images_dir")

    if [[ -z "$platform_soc" || -z "$uboot_config" || -z $kernel_config ]]; then
        _rkbuild_log_error "platform_soc or uboot_config or kernel_config is empty, please run rkbuild_setup first."
        return 1
    fi

    _rkbuild_create_dir "$IMAGES_DIR"

    unset BUILD_NUMBER
    export BUILD_NUMBER=$build_number

    local do_uboot=0 do_kernel=0 do_vendor=0 do_ssi=0 do_all=0

    for component in "$@"; do
        case "$component" in
            ssi) do_ssi=1 ;;
            uboot) do_uboot=1 ;;
            kernel) do_kernel=1 ;;
            vendor) do_vendor=1 ;;
            all)
                do_all=1
                do_ssi=1
                do_vendor=1
                do_kernel=1
                do_uboot=1;;
            *) _rkbuild_log_error "Unknow component: $component"; rkbuild_usage; return 1 ;;
        esac
    done

    if [[ $do_ssi -eq 1 ]]; then
        _rkbuild_log_warn "Starting build ssi..."
        _rkbuild_run_in_vnd << EOF
        pushd "$Android_SYSTEM_SDK"
        source build/envsetup.sh
        lunch $system_lunch

        _rkbuild_clean_file "$Android_SYSTEM_SDK/out/dist"
        $(_rkbuild_export_grf_env)
        make dist "-j$build_thread"
        if [ $? -ne 0 ]; then
            _rkbuild_log_error "Build ssi failed!"
            popd
            return 1
        fi

        echo "Build ssi ok!"
        popd
EOF
    fi

    if [[ $do_uboot -eq 1 ]]; then
        _rkbuild_log_warn "Starting build u-boot..."
        _rkbuild_run_in_vnd <<EOF
        pushd $Android_VENDOR_SDK
        source build/envsetup.sh
        $(_rkbuild_export_grf_env)
        cd u-boot && make clean && make mrproper && make distclean && make $uboot_config && ./make.sh && cd -
        if [ $? -ne 0 ]; then
            echo "Build u-boot failed!"
            popd
            return 1
        fi
        cp -af u-boot/*_loader_*.bin $IMAGES_DIR/MiniLoaderAll.bin
        cp -af u-boot/uboot.img $IMAGES_DIR/uboot.img
        if [[ -f "u-boot/trust.img" ]]; then
            cp -af u-boot/trust.img $IMAGES_DIR/trust.img
        fi

        echo "Build u-boot ok!"
        popd
EOF
    fi

    if [[ $do_kernel -eq 1 && $do_vendor -eq 1 ]]; then
        _rkbuild_log_warn "Starting build kernel+vendor..."
        _rkbuild_clean_file "$Android_VENDOR_SDK/out/dist"

        _rkbuild_run_in_vnd <<EOF
        pushd $Android_VENDOR_SDK
        source build/envsetup.sh
        lunch $vendor_lunch
        $(_rkbuild_export_grf_env)
        ./build.sh -CKAd $kernel_dts -J"$build_thread"
        if [ $? -ne 0 ]; then
            echo "Build vendor failed!"
            popd
            return 1
        fi
        ./mkimage.sh
        rsync -a --exclude='super.img' "rockdev/Image-$vendor_product/" "$IMAGES_DIR/"

        echo "Build vendor ok!"
        popd
EOF
    elif [[ $do_kernel -eq 1 ]]; then
        _rkbuild_log_warn "Starting build kernel..."
        _rkbuild_run_in_vnd <<EOF
        pushd $Android_VENDOR_SDK
        source build/envsetup.sh
        lunch $vendor_lunch
        $(_rkbuild_export_grf_env)
        ./build.sh -CKd $kernel_dts -J"$build_thread"
        if [ $? -ne 0 ]; then
            echo "Build kernel failed!"
            popd
            return 1
        fi
        cp -af "$kernel_path/resource.img" "$IMAGES_DIR/"
        cp -af "out/target/product/$vendor_product/vendor_boot.img" "$IMAGES_DIR/"
        cp -af "out/target/product/$vendor_product/vendor_boot-debug.img" "$IMAGES_DIR/"

        echo "Build kernel ok!"
        popd
EOF
    elif [[ $do_vendor -eq 1 ]]; then
        _rkbuild_log_warn "Starting build vendor..."
        _rkbuild_clean_file "$Android_VENDOR_SDK/out/dist"

        _rkbuild_run_in_vnd <<EOF
        pushd $Android_VENDOR_SDK
        source build/envsetup.sh
        lunch $vendor_lunch
        $(_rkbuild_export_grf_env)
        make dist -j"$build_thread"
        if [ $? -ne 0 ]; then
            echo "Build vendor failed!"
            popd
            return 1
        fi
        ./mkimage.sh
        rsync -a --exclude='super.img' "rockdev/Image-$vendor_product/" "$IMAGES_DIR/"

        echo "Build vendor ok!"
        popd
EOF
    fi

    if [[ $do_all -eq 1 ]]; then
        if [[ $? -ne 0 ]]; then
            _rkbuild_log_error "❌ some modules build failed. Skipping rkbuild_merge and rkbuild_mkupdate."
            return 1
        fi

        rkbuild_merge
        if [[ $? -ne 0 ]]; then
            _rkbuild_log_error "❌ rkbuild_merge failed. Skipping rkbuild_mkupdate."
            return 1
        fi

        rkbuild_mkupdate
        return 0
    fi
}

_rkbuild_build_completions() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    opts="uboot kernel ssi vendor all"
    COMPREPLY=( $(compgen -W "${opts}" -- "$cur") )
}

complete -F _rkbuild_build_completions rkbuild_build

function rkbuild() {
    case "$1" in
        setup)
            shift
            rkbuild_setup "$@"
            ;;
        reset)
            rkbuild_reset
            ;;
        status)
            rkbuild_status
            ;;
        pathmod)
            rkbuild_pathmod "$2"
            ;;
        mkupdate)
            rkbuild_mkupdate
            ;;
        merge)
            rkbuild_merge
            ;;
        build)
            shift
            echo "Will build components: $*"
            for component in "$@"; do
                rkbuild_build "$component"
            done
            ;;
        mkbts)
            rkbuild_mkbts
            ;;
        mkrelease)
            rkbuild_mkrelease
            ;;
        help|*)
            rkbuild_usage
            ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    if [[ $# -eq 0 ]]; then
        rkbuild_usage
        return 1
    fi
    rkbuild "$@"
fi
