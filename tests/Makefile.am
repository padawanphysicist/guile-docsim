TESTS = test-docsim.scm

TEST_EXTENSIONS = .scm

SCM_LOG_COMPILER = $(GUILE)
AM_SCM_LOG_FLAGS = --no-auto-compile -L $(top_srcdir)

CLEANFILES = $(TESTS:%.scm=%.log)

EXTRA_DIST = $(TESTS) runner.scm $(wildcard documents/*)
