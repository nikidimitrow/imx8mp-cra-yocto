# SPDX-License-Identifier: Apache-2.0
require recipes-core/images/core-image-minimal.bb

SUMMARY = "Development image with a root login. Never use it in a product."

# Root can log in on the serial console without a password
IMAGE_FEATURES += "empty-root-password allow-empty-password"
