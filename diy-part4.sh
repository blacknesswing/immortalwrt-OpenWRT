#!/bin/bash
#
# Copyright (c) 2019-2020 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part4.sh
# Description: OpenWrt DIY script part 4 (After Update feeds)
#              AX3000 only (Cudy TR3000 v1 256MB, mediatek/filogic).
#              Same shape as diy-part3.sh (X86), but with AX3000 values.
#              Used by 25.12_AX3000.yml via DIY_P2_SH: diy-part4.sh.
#              Do NOT point X86/R2s workflows at this file.
#

# -----------------------------
# 一、修改默认 IP
# -----------------------------
# 192.168.2.1：避开 F50 的 192.168.0.1，也避开家里软路由的 192.168.50.1
sed -i 's/192.168.1.1/192.168.2.1/g' package/base-files/files/bin/config_generate

# -----------------------------
# 二、修改机器名称
# -----------------------------
sed -i 's/ImmortalWrt/OpenWrt-AX3000/g' package/base-files/files/bin/config_generate

# -----------------------------
# 三、在概览页面显示编译日期和构建者信息
# -----------------------------
sed -i "s/%D %V/%D %V | Build by Blacknesswing | Compiled on $(date '+%Y-%m-%d') |/g" \
    package/base-files/files/usr/lib/os-release

# -----------------------------
# 四、说明：这里没有 diy-part2.sh 的 rockchip 换口，
#    也没有 diy-part3.sh 的 fix-x86-model 脚本
#    TR3000 是 mediatek/filogic，WAN/LAN 默认就是对的，
#    也没有 DMI，装 x86 型号修复脚本反而会把型号写成 X86 Router。
# -----------------------------

# -----------------------------
# 五、临时 workaround：Rust 1.96.0 CI LLVM 404（2026-12-01）
# -----------------------------
# 同 diy-part3.sh 第 6 节：immortalwrt/packages openwrt-25.12 仍是 rust 1.96.0 + llvm.download-ci-llvm=true，
# 预编译 LLVM 已过期，下载返回 404（immortalwrt/packages#2022），上游未修。
# 改成 false 后从源码编译 LLVM，能编过但慢很多（多 1 小时以上）。
# 上游修好（升到 1.96.1 或改回 false）后删掉这节。本节只改本次拉取的 feeds，
# 不污染源码仓库。
sed -i 's/--set=llvm.download-ci-llvm=true/--set=llvm.download-ci-llvm=false/' feeds/packages/lang/rust/Makefile
grep -q 'llvm.download-ci-llvm=false' feeds/packages/lang/rust/Makefile || { echo 'Rust workaround 未生效'; exit 1; }
echo 'Rust workaround 已生效：download-ci-llvm=false'
