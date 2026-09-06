#!/bin/sh
# 确保以 root 执行，或 sudo ./build.sh

version="21.3-Omega"
source_img="CoreELEC-Amlogic-ng.arm-${version}-Generic.img.gz"
img=${source_img%.gz}
url="https://github.com/CoreELEC/CoreELEC/releases/download/${version}/${source_img}"
target="CoreELEC-Amlogic-ng.arm-${version}-E900V22C-$(date +%Y.%m.%d).img"
mount="target"
common="common-files"

# 准备阶段
wget -O ${source_img} ${url}
gunzip ${source_img}
mkdir -p ${mount}

# 挂载 boot 分区（偏移 4MB）
mount -o loop,offset=4194304 ${img} ${mount}
cp ${common}/e900v22c.dtb ${mount}/dtb.img

# 解压 SYSTEM 并修改
unsquashfs -d SYSTEM-root ${mount}/SYSTEM
cp ${common}/wifi_dummy.conf SYSTEM-root/usr/lib/modules-load.d/
cp ${common}/sprd_sdio-firmware-aml.service SYSTEM-root/usr/lib/systemd/system/
cp ${common}/fs-resize SYSTEM-root/usr/lib/libreelec/
cp ${common}/rc_maps.cfg SYSTEM-root/usr/config/
cp ${common}/e900v22c.rc_keymap SYSTEM-root/usr/config/rc_keymaps/
cp ${common}/keymap.hwdb SYSTEM-root/usr/config/hwdb.d/
chmod 0644 SYSTEM-root/usr/lib/modules-load.d/wifi_dummy.conf
chmod 0644 SYSTEM-root/usr/lib/systemd/system/sprd_sdio-firmware-aml.service
chmod 0775 SYSTEM-root/usr/lib/libreelec/fs-resize
chmod 0644 SYSTEM-root/usr/config/rc_maps.cfg
chmod 0644 SYSTEM-root/usr/config/rc_keymaps/e900v22c
chmod 0644 SYSTEM-root/usr/config/hwdb.d/keymap.hwdb
ln -s ../sprd_sdio-firmware-aml.service SYSTEM-root/usr/lib/systemd/system/multi-user.target.wants/

# 重新打包 SYSTEM
mksquashfs SYSTEM-root SYSTEM -comp lzo -Xalgorithm lzo1x_999 -Xcompression-level 9 -b 524288 -no-xattrs
rm ${mount}/SYSTEM.md5 ${mount}/SYSTEM
mv SYSTEM ${mount}/SYSTEM
md5sum ${mount}/SYSTEM > ${mount}/SYSTEM.md5
rm -rf SYSTEM-root
umount ${mount}

# 挂载 data 分区（偏移 ~516MB）并添加 Kodi 配置
mount -o loop,offset=541065216 ${img} ${mount}
mkdir -p ${mount}/.kodi/userdata/keymaps
cp ${common}/advancedsettings.xml ${mount}/.kodi/userdata/
cp ${common}/backspace.xml ${mount}/.kodi/userdata/keymaps/
chmod 0644 ${mount}/.kodi/userdata/advancedsettings.xml
chmod 0644 ${mount}/.kodi/userdata/keymaps/backspace.xml
umount ${mount}

# 重命名并压缩
mv ${img} ${target}
gzip ${target}