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
  #:use-module (docsim utils))

(define*-public (compute-scores query paths)
  (let* ((docs (corpus paths))
         (stoplist (stoplist))
         (query-tokens (tokenize query stoplist))
         (ndocs (length docs))
         (count 0))
    (let* (;; Passo A: Carregar e Tokenizar todos os documentos do corpus
           (corpus-tokens (map (lambda (file) 
				 (tokenize (read-file-content file) stoplist))
			       docs))
           ;; Passo B: Construir mapa de IDFs UMA UNICA VEZ em O(N_total)
           (idf-table (build-idf-table corpus-tokens))
           ;; Passo C: Comparar Query contra todos os documentos em O(Q + D) por arquivo
           (scores
            (map (lambda (doc)
                   (let* ((doc-tokens (tokenize (read-file-content doc) stoplist))                            
                          (score (compute-similarity query-tokens doc-tokens idf-table)))
                     (cons doc score)))
                 docs)))
      ;; Remove os documentos com score nulo
      (sort (filter (lambda (p) (positive? (cdr p))) scores)
            (lambda (x y)
              (> (cdr x) (cdr y)))))))

(define (print-alist alist)
  (for-each (lambda (pair)
              (format #t "~,4f ~a~%" (cdr pair) (car pair)))
            alist))

(define-public (docsim query paths)
  (let* ((scores (compute-scores query paths)))
    (print-alist scores)))
