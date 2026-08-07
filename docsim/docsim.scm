;;; Commentary:

#| This module defines the main logic of @command{docsim}. |#

;;; Code:

(define-module (docsim docsim)
  #:use-module (docsim nltk corpus)
  #:use-module (docsim nltk stoplist)
  #:use-module (docsim nltk tokenize)
  #:use-module (docsim nltk similarity)
  #:use-module (ice-9 format)
  #:use-module (srfi srfi-1)
  #:use-module (srfi srfi-43)
  #:use-module (ice-9 optargs)
  #:use-module (scriba scriba)
  #:use-module (scriba auto) 
  #:use-module (docsim utils))

(define*-public (compute-scores query paths)
  (let* ((s (scriba-auto-logger))         
         (current-module-name (module-name (current-module)))         
         (docs (corpus paths))
         (stoplist (stoplist))
         (query-tokens (tokenize query stoplist))
         (ndocs (length docs))
         (count 0))
    (log-info s "[~a] Starting `compute-scores' for query: \"~a\" in ~a documents~%" 
              current-module-name query ndocs)
    (log-info s "[~a] Search paths: ~a~%" 
              current-module-name paths)
    (if (null? docs)
        (begin ;; Alert: empty corpus
          (log-warning s "[~a] No document found in given paths." current-module-name)
          '())
        (let* (;; Passo A: Carregar e Tokenizar todos os documentos do corpus
               (_ (log-debug s "[~a] Loading e tokenizing corpus..." current-module-name))
               (corpus-tokens (map (lambda (file) 
				     (tokenize (read-file-content file) stoplist))
			           docs))
               ;; Passo B: Construir mapa de IDFs UMA UNICA VEZ em O(N_total)
               (_ (log-debug s "[~a] Building IDF table..." current-module-name))
               (idf-table (build-idf-table corpus-tokens))
               ;; Passo C: Comparar Query contra todos os documentos em O(Q + D) por arquivo
               (scores
                (map (lambda (doc)
                       (let* ((doc-tokens (tokenize (read-file-content doc) stoplist))                            
                              (score (compute-similarity query-tokens doc-tokens idf-table)))
                         (cons doc score)))
                     docs))
               ;; Filter and sort the scores
               (filtered-scores (filter (lambda (p) (positive? (cdr p))) scores))
               (sorted-scores (sort filtered-scores
                                    (lambda (x y) (> (cdr x) (cdr y))))))
          ;; Final results and metrics
          (log-info s "[~a] Search concluded. ~a/~a documents with positive score.~%" 
                    current-module-name (length filtered-scores) ndocs)
          sorted-scores))))

(define (print-alist alist)
  (for-each (lambda (pair)
              (format #t "~,4f ~a~%" (cdr pair) (car pair)))
            alist))

(define-public (docsim query paths)
  (let* ((scores (compute-scores query paths)))
    (print-alist scores)))
