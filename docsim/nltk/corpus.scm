(define-module (docsim nltk corpus)
  #:use-module (docsim utils))

(define-public (corpus paths)
  (collect-files paths))
