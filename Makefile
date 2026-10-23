# Standalone out-of-tree Kbuild build for TechNexion's tevs V4L2 subdev
# driver, in the standard OE/Yocto external-kernel-module form (as used by
# module.bbclass / `petalinux-create -t modules`): the `modules` target
# re-invokes the real kernel's Kbuild tree against this module's source.
#
# Yocto/PetaLinux builds (module.bbclass) pass KERNEL_SRC automatically.
# For a manual, ad-hoc build against a prebuilt kernel tree, pass it
# explicitly:
#
#   make KERNEL_SRC=/path/to/linux-k26_sm-standard-build

obj-m := tevs.o
tevs-objs := tevs_main.o

SRC := $(shell pwd)

modules:
	$(MAKE) -C $(KERNEL_SRC) M=$(SRC) modules

modules_install:
	$(MAKE) -C $(KERNEL_SRC) M=$(SRC) modules_install

clean:
	rm -f *.o *~ core .depend .*.cmd *.ko *.mod.c
	rm -f Module.markers Module.symvers modules.order
	rm -rf .tmp_versions Modules.symvers

.PHONY: modules modules_install clean
