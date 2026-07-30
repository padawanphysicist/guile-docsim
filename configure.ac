#
# configure.ac --- Entry point for autotools
#

AC_INIT([guile-docsim], [0.1.0-beta], [victor_santos@fisica.ufc.br])

# (autoconf)Top > Setup > Input
#
# File that is in the package's source directory; configure
# checks for this file's existence to make sure that the directory
# that it is told contains the source code in fact does.
AC_CONFIG_SRCDIR([docsim/docsim.scm])
# Place for auxiliary scripts
AC_CONFIG_AUX_DIR([build-aux])

# Run the necessary macros for operation of generated Makefiles
# `foreign` prevent automake complaining about some unecessary files
AM_INIT_AUTOMAKE([foreign])

# Less verbose build output
AM_SILENT_RULES([yes])

# Define C compiler (because we are using a C shared library)
AC_PROG_CC
# Start libtool
LT_INIT([shared disable-static])

# Guile specific autoconf settings
#
# (guile)Top > Programming in C > Autoconf Support
# 
GUILE_PKG([3.0])
GUILE_PROGS
#GUILE_SITE_DIR

AC_CONFIG_FILES([
  Makefile
  lib/Makefile
  scripts/Makefile
])

# AC_CONFIG_FILES([pre-inst-env], [chmod +x pre-inst-env])
AC_CONFIG_FILES([scripts/docsim], [chmod +x scripts/docsim])

AC_OUTPUT
