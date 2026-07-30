(define-module (docsim nltk tokenize)
  #:use-module (ice-9 rdelim)
  #:use-module (srfi srfi-13)   ; string-tokenize
  #:use-module (srfi srfi-14)   ; char-set procedures
  #:use-module (docsim nltk stemmer))

;; define o que o programa considera como um caractere válido dentro
;; de uma palavra
(define +word-char-set+
  (char-set-intersection
   char-set:graphic
   ;; qualquer caractere imprimível que NÃO seja parênteses,
   ;; colchetes, chaves, aspas, vírgula, ponto-e-vírgula ou ponto.
   (char-set-complement (string->char-set "()[]{}\",;.?!:/"))))

(define-public (tokenize text stoplist)
  "Converte o texto em uma lista de tokens normalizados."
  (let* ((raw-tokens (string-tokenize (string-downcase text) +word-char-set+))
         (filtered   (filter (lambda (w) (not (hash-ref stoplist w #f))) raw-tokens)))
    (map stem-word filtered)))
