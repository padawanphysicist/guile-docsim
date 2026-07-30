(define-module (docsim nltk stemmer)
  #:use-module (ice-9 optargs)
  #:use-module (docsim nltk porter))

(define* (simple-stem-word word #:key (lang 'en))
  "Aplica stemming simples a WORD."
  (cond
   ((string-suffix? "ing" word)
    (substring word 0 (- (string-length word) 3)))
   ((string-suffix? "ies" word)
    (string-append (substring word 0 (- (string-length word) 3)) "y"))
   ((string-suffix? "es" word)
    (substring word 0 (- (string-length word) 2)))
   ((string-suffix? "s" word)
    (substring word 0 (- (string-length word) 1)))
   ((string-suffix? "ed" word)
    (substring word 0 (- (string-length word) 2)))
   ((string-suffix? "ly" word)
    (substring word 0 (- (string-length word) 2)))
   (else word)))

(define*-public (stem-word word #:key (lang 'en) (method 'porter))
  (cond
   ((eq? method 'porter) ;; Padrão: Porter
    (porter-stem word))))
