#
# Copyright 2024 Rockchip Limited
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

PRODUCT_MAKEFILES := \
    $(LOCAL_DIR)/ssi_16_arm64/ssi_16_arm64.mk \
    $(LOCAL_DIR)/ssi_16_arm64/ssi_16_arm64_go.mk

COMMON_LUNCH_CHOICES := \
    ssi_16_arm64-trunk_staging-userdebug \
    ssi_16_arm64-trunk_staging-user \
    ssi_16_arm64_go-trunk_staging-userdebug \
    ssi_16_arm64_go-trunk_staging-user
