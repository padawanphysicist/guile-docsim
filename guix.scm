;;; guix.scm --- Development Guix recipe

;;; Code:

(use-modules (guix packages)
             (guix download)
             (guix gexp)
             (guix git-download)
             (guix build-system gnu)
             (guix licenses)
             (gnu packages autotools)
             (gnu packages guile)
             (gnu packages pkg-config)
             (gnu packages guile-xyz))

(define-public guile-docsim
  (package
   (name "guile-docsim")
   (version "0.1.0-beta")
   (source
    (let ((dir (dirname (current-filename))))
      (local-file dir "docsim-checkout"
                  #:recursive? #t
                  #:select? (git-predicate dir))))
   (build-system gnu-build-system)
   (arguments
    (list
     #:phases
     #~(modify-phases %standard-phases
                      (add-after 'install 'wrap-binaries
                                 (lambda* (#:key outputs #:allow-other-keys)
                                   (let* ((out (assoc-ref outputs "out"))
                                          (bin (string-append out "/bin/docsim"))
                                          (lib-c (string-append out "/lib"))
                                          (site (string-append out "/share/guile/site/3.0"))
                                          (ccache (string-append out "/lib/guile/3.0/site-ccache")))
                                     (wrap-program bin
                                                   `("GUILE_LOAD_PATH" ":" prefix (,site))
                                                   `("GUILE_LOAD_COMPILED_PATH" ":" prefix (,ccache))
                                                   `("LD_LIBRARY_PATH" ":" prefix (,lib-c)))))))))
   (native-inputs
    (list autoconf
          automake
          libtool
          pkg-config
          guile-3.0))
   (inputs
    (list guile-3.0 guile-scriba))
   (synopsis "Command-line tool for searching and comparing text documents.")
   (description "Information retrieval tool, with results ranked by textual similarity.")
   (home-page "https://codeberg.org/padawanphysicist/guile-docsim/")
   (license gpl3+)))

guile-docsim
