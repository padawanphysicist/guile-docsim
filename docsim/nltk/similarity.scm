(define-module (docsim nltk similarity)
  #:use-module (docsim utils)
  #:use-module (docsim nltk tokenize)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-43)
  #:use-module (ice-9 hash-table)
  #:use-module (ice-9 optargs))

(define-public (build-idf-table corpus-docs)
  "Retorna uma Hash Table com o valor IDF para cada palavra do corpus.
   corpus-docs e uma lista de listas de tokens: '((t1 t2) (t2 t3 t4) ...)"
  (let ((num-docs (length corpus-docs))
        (doc-freqs (make-hash-table 1024))
        (idf-table (make-hash-table 1024)))
    
    ;; 1. Conta em quantos documentos cada token unico aparece
    (for-each
     (lambda (doc-tokens)
       (let ((seen-in-doc (make-hash-table 64)))
         (for-each
          (lambda (token)
            (unless (hash-ref seen-in-doc token #f)
              (hash-set! seen-in-doc token #t)
              (hash-set! doc-freqs token (+ (hash-ref doc-freqs token 0) 1))))
          doc-tokens)))
     corpus-docs)

    ;; 2. Calcula IDF com logaritmo natural: ln(1 + (N / df))
    (hash-for-each
     (lambda (token df)
       (let ((idf (log (+ 1.0 (/ (exact->inexact num-docs) df)))))
         (hash-set! idf-table token idf)))
     doc-freqs)

    idf-table))

(define-public (compute-tfidf-cosine-similarity query-tokens doc-tokens idf-table)
  "Calcula a similaridade de cosseno usando peso TF-IDF entre query e documento."
  (if (or (null? query-tokens) (null? doc-tokens))
      0.0
      (let ((q-tf (make-hash-table 64))
            (d-tf (make-hash-table 256))
            (dot-product 0.0)
            (norm-q 0.0)
            (norm-d 0.0))

        ;; 1. Frequencia da Query (TF_q)
        (for-each (lambda (t) (hash-set! q-tf t (+ (hash-ref q-tf t 0) 1)))
                  query-tokens)

        ;; 2. Frequencia do Documento (TF_d)
        (for-each (lambda (t) (hash-set! d-tf t (+ (hash-ref d-tf t 0) 1)))
                  doc-tokens)

        ;; 3. Produto Escalar (Q · D) e Norma da Query ||Q||^2 com TF-IDF
        (hash-for-each
         (lambda (token tf-q)
           (let* ((idf (hash-ref idf-table token 0.0))
                  (w-q (* tf-q idf)))
             (set! norm-q (+ norm-q (* w-q w-q)))
             (let ((tf-d (hash-ref d-tf token 0)))
               (when (> tf-d 0)
                 (let ((w-d (* tf-d idf)))
                   (set! dot-product (+ dot-product (* w-q w-d))))))))
         q-tf)

        ;; 4. Norma do Documento ||D||^2 com TF-IDF
        (hash-for-each
         (lambda (token tf-d)
           (let* ((idf (hash-ref idf-table token 0.0))
                  (w-d (* tf-d idf)))
             (set! norm-d (+ norm-d (* w-d w-d)))))
         d-tf)

        ;; 5. Cosseno TF-IDF
        (if (or (zero? norm-q) (zero? norm-d))
            0.0
            (/ dot-product (* (sqrt norm-q) (sqrt norm-d)))))))

;; API pública
(define-public (compute-similarity query-tokens doc-tokens idf-table)
  (compute-tfidf-cosine-similarity query-tokens doc-tokens idf-table))


;; (define (norm V)
;;   (sqrt (vector-fold + 0 (vector-map (lambda (_ x) (* x x)) V))))
;; (define (dot-product U V)
;;   (vector-fold + 0 (vector-map * U V)))
;; (define-public (cosine-similarity A B)
;;   (/ (dot-product A B) (* (norm A) (norm B))))

;; (define (term-frequency doc stoplist)
;;   (let* ((doc-str (string-downcase doc))
;;         (doc-tokens (tokenize doc-str stoplist)))
;;   (fold
;;    (lambda (item accumulator)
;;      (let ((pair (assoc item accumulator)))
;;        (if pair
;;            (begin
;;              (set-cdr! pair (+ 1 (cdr pair)))
;;              accumulator)         
;;            (cons (cons item 1) accumulator))))
;;    '()
;;    doc-tokens)))

;; (define (tf t d stoplist)
;;   (let* ((tbl (term-frequency d stoplist))
;;          (freq (assoc-ref tbl t)))
;;     (if freq
;;         (/ freq (fold + 0.0 (map cdr tbl)))
;;         0)))

;; (define (idf t D stoplist)
;;   (let* ((N (length D)) ;; Número total de documentos do corpus
;;          (nt (length (filter (lambda (s) (> s 0)) (map (lambda (d) (tf t d stoplist)) D)))) ;; Número de documentos onde o termo t aparece
;;          )
;;     (begin
;;       (if (= nt 0)
;;           0
;;           ;;(+ 1  (log (+ 1 (/ N nt))))
;;           (/ (log (/ N nt)) (log 10)) ;; base 10
;;           ;; Smooth IDF: garante que todos recebam um peso minimo
;;           ;;(+ 0 (/ (log (/ (+ 1 N) (+ 1 nt))) (log 10)))
;;           )
;;       ;;(/ (log (/ N nt)) (log 10)) ;; base 10
;;       )
;;     ))

;; (define-public (tfidf t d D stoplist)
;;   (* (tf t d stoplist) (idf t D stoplist)))

;; (define-public (str->vsm doc corpus stoplist)
;;   "Converte a string para um vetor"
;;   (let* ((corpus-tokens (list->vector
;;                          (delete-duplicates
;;                           (concatenate
;;                            (map (lambda (d)
;;                                   (tokenize (read-file-content d)
;;                                             stoplist))
;;                                 corpus)))))         
;;          (res (make-array 0 (vector-length corpus-tokens))))
;;     (vector-for-each
;;      (lambda (idx tk)
;;        (vector-for-each (lambda (_ q)
;;                           (if (string= q tk)
;;                               (vector-set! res idx
;;                                            (tfidf q tk corpus stoplist))))
;;                         (list->vector (tokenize doc stoplist))))
;;      corpus-tokens)
;;     res))
