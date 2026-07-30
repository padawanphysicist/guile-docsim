# Define target installation directories using Autoconf-provided variables
# moddir: where .scm files go (e.g., /usr/share/guile/site/3.0)
# ccachedir: where bytecode .go files go (e.g., /usr/lib/guile/3.0/site-ccache)
# moddir        = $(GUILE_SITE_DIR)
# ccachedir     = $(GUILE_SITE_CCACHE)

moddir = $(datadir)/guile/site/$(GUILE_EFFECTIVE_VERSION)
ccachedir  = $(libdir)/guile/$(GUILE_EFFECTIVE_VERSION)/site-ccache

nobase_dist_mod_DATA = $(SOURCES)
nobase_ccache_DATA = $(GOBJECTS)

SUBDIRS = lib scripts

# List all your Guile Scheme source files
SOURCES = \
  docsim/cli.scm \
  docsim/docsim.scm \
  docsim/utils.scm \
  docsim/nltk/corpus.scm \
  docsim/nltk/porter.scm \
  docsim/nltk/similarity.scm \
  docsim/nltk/stemmer.scm \
  docsim/nltk/stoplist.scm \
  docsim/nltk/tokenize.scm

# Generate the list of bytecode object targets
GOBJECTS = $(SOURCES:%.scm=%.go)

# Tell Automake where to install the source and compiled files
nobase_mod_DATA      = $(SOURCES)
nobase_ccache_DATA   = $(GOBJECTS)

# Ensure source files are included in the source distribution package (make dist)
EXTRA_DIST = $(SOURCES)

# Compilation rule: Suffix rule to compile .scm into .go using 'guild'
# We include local paths (-L) so modules can resolve dependencies during build
.scm.go:
	$(AM_V_GEN)$(GUILD) compile -L $(top_srcdir) -L $(top_builddir) -o "$@" "$<"

# Clean up bytecode files during 'make clean' or 'make mostlyclean'
CLEANFILES = $(GOBJECTS)


#ACLOCAL_AMFLAGS = -I build-aux

# Arquivos de código-fonte
# SOURCES = \
# 	docsim/docsim.scm \
# 	docsim/cli.scm \
# 	docsim/utils.scm

# Arquivos compilados (.go)
# GOBJECTS = $(SOURCES:.scm=.go)

# nobase_mod_DATA = $(SOURCES) $(NOCOMP_SOURCES)
# #nobase_nodist_obj_DATA = $(GOBJECTS)
# nobase_go_DATA = $(GOBJECTS)
# nobase_nodist_go_DATA = $(GOBJECTS)

# GUILE_WARNINGS = -Wunbound-variable -Warity-mismatch -Wformat
# SUFFIXES = .scm .go
# # Regra de compilação .scm -> .go
# .scm.go:
# 	$(AM_V_GEN)$(top_builddir)/pre-inst-env $(GUILD) compile $(GUIFLAGS) $(GUILE_WARNINGS) -o "$@" "$<"

# # Limpeza dos arquivos de bytecode
# CLEANFILES = $(GOBJECTS)
# #EXTRA_DIST = $(SOURCES) pre-inst-env.in
# #EXTRA_DIST = $(SOURCES) $(NOCOMP_SOURCES)
# # Garante que o Autotools inclua o arquivo no tarball e no 'make dist'
#EXTRA_DIST = pre-inst-env.in $(wildcard tests/documents/*) bin/gdocsim
# # Define qual script vai para a pasta /bin quando instalado
# bin_SCRIPTS = bin/gdocsim
#CLEANFILES = bin/gdocsim
