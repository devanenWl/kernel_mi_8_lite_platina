#!/sbin/sh
# AnyKernel3 Ramdisk Mod Script
# Minimal Mi 8 Lite / platina template.

properties() {
  echo "kernel.string=Mi 8 Lite KernelSU-Next + SuSFS"
  echo "do.devicecheck=1"
  echo "do.modules=0"
  echo "do.systemless=1"
  echo "do.cleanup=1"
  echo "device.name1=platina"
  echo "device.name2=Xiaomi Mi 8 Lite"
}

block=/dev/block/bootdevice/by-name/boot;
is_slot_device=0;
ramdisk_compression=auto;
patch_vbmeta_flag=auto;

. tools/ak3-core.sh

ui_print " "
ui_print "Setting up Mi 8 Lite KernelSU-Next + SuSFS package..."

split_boot
flash_boot
