;;; porter.scm --- FFI for the Porter Stemming Algorithm

(define-module (docsim nltk porter)
  #:use-module (system foreign)
  #:use-module (system foreign-library)
  #:use-module (rnrs bytevectors)
  #:use-module (ice-9 exceptions)
  #:export (porter-stem))

;; Carregar a biblioteca compartilhada (veja ../../lib/porter_stemmer.c)
(define libporter
  (guard (ex
          (else (display ex)(newline)))
    (load-foreign-library "libporter.so"
                          #:global? #t
                          #:search-path
                          (delete #f
                                  (list (getenv "GUILE_SYSTEM_EXTENSIONS_PATH")
                                        (getenv "LD_LIBRARY_PATH")
                                        "/usr/local/lib"
                                        "/usr/lib"
                                        "/lib"
                                        "lib/.libs")))))

;; 2. Definir as bindings FFI
(define create-stemmer
  (pointer->procedure '*
                      (dynamic-func "create_stemmer" libporter)
                      '()))

(define free-stemmer
  (pointer->procedure void
                      (dynamic-func "free_stemmer" libporter)
                      (list '*)))

(define c-stem
  (pointer->procedure int
                      (dynamic-func "stem" libporter)
                      (list '* '* int)))

;; 3. Função idiomatica em Scheme
(define (porter-stem word)
  "Recebe uma string 'word' e retorna sua versão radical (stemmed)."
  (let* ((lower-word (string-downcase word))
         (bv (string->utf8 lower-word))
         (len (bytevector-length bv)))
    (if (<= len 1)
        lower-word
        (let ((handle (create-stemmer))
              (ptr (bytevector->pointer bv)))
          (dynamic-wind
            (lambda () #f)
            (lambda ()
              ;; A função `stem` em C usa índice baseado em 0 até (k) inclusive.
              ;; Passamos (len - 1) como o argumento 'k'.
              (let* ((new-k (c-stem handle ptr (- len 1)))
                     (new-len (+ new-k 1))
                     (result-bv (make-bytevector new-len)))
                (bytevector-copy! bv 0 result-bv 0 new-len)
                (utf8->string result-bv)))
            (lambda ()
              ;; Garante a liberação do ponteiro mesmo se ocorrer uma exceção
              (free-stemmer handle)))))))
