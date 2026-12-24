# SPDX-License-Identifier: Apache-2.0
# openembedded-core builds U-Boot in <config>-<type>, but do_deploy in this
# recipe still looks in <config>. Link the old name to the new directory.
do_deploy:prepend:olimex-imx8mp-evb() {
    ln -sfn ${UBOOT_CONFIG_BASENAME}_defconfig-${UBOOT_CONFIG} ${B}/${UBOOT_CONFIG_BASENAME}_defconfig
}