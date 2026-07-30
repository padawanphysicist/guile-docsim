;;; Commentary:

#| This module defines the command-line interface of the
@command{docsim} program. |#

;;; Code:

(define-module (docsim cli)
  #:use-module (ice-9 getopt-long)
  #:use-module (ice-9 format)
  #:use-module (docsim docsim))

(define *version* "0.1.0-beta")

(define (show-help)
  (display "\
Usage:
    docsim [OPTION...] QUERY [PATH...]

Options:

    -h, --help
        display this help message
    --version
        print the current version and exit
"))

(define-public (cli args)
  (let* ((option-spec '((help    (single-char #\h) (value #f))
                        (version (value #f))))
         (options (getopt-long args option-spec))
         (help-wanted? (option-ref options 'help #f))
         (version-wanted? (option-ref options 'version #f))
         (free-args (option-ref options '() '()))
         (query (if (null? free-args) #f (car free-args)))
         (paths (if (null? free-args) #f (let ((p (cdr free-args))) (if (null? p) '(".") p)))))    
    (when (or help-wanted?)
      (show-help)
      (exit 0))
    (when version-wanted?
      (format #t "docsim v~a~%" *version*)
      (exit 0))
    (when (or (not query) (not paths))
      (format #t "Error: must give QUERY and PATH~%")
      (exit 1))
    
    (docsim query paths)))


