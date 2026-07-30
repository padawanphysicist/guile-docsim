;;; (tests test-nltk) --- Test NLTK module.

(define-module (tests test-nltk)
  #:use-module (docsim nltk stemmer)
  #:use-module (docsim nltk tokenize)
  #:use-module (docsim nltk similarity)
  #:use-module (docsim nltk stoplist)
  #:use-module (srfi srfi-64)
  #:use-module (tests runner))

(test-runner-factory docsim:test-runner)

(test-begin "test-nltk")

;; Test stem-word
(test-group "stemmer"
  (test-equal "stemming running" "run" (stem-word "running"))
  (test-equal "stemming computers" "comput" (stem-word "computers"))
  (test-equal "stemming stems" "stem" (stem-word "stems")))

;; Test stoplist
(test-group "stoplist"
  (let ((sl (stoplist)))
    (test-assert "contains standard stopword 'the'" (hash-ref sl "the"))
    (test-assert "contains standard stopword 'and'" (hash-ref sl "and"))
    (test-assert "does not contain 'computer'" (not (hash-ref sl "computer" #f)))))

;; Test tokenize
(test-group "tokenize"
  (let* ((sl (stoplist))
         (tokens (tokenize "The quick brown fox jumps over the lazy dog." sl)))
    ;; "the", "over" are in stoplist. Let's see.
    ;; "quick", "brown", "fox", "jumps" -> "jump", "lazy", "dog"
    (test-assert "does not contain 'the'" (not (member "the" tokens)))
    (test-assert "contains stemmed 'jump'" (member "jump" tokens))
    (test-assert "contains 'quick'" (member "quick" tokens))))

;; Test similarity: build-idf-table and compute-similarity
(test-group "similarity"
  (let* ((doc1 '("comput" "scienc" "system"))
         (doc2 '("scienc" "inform" "retriev"))
         (corpus (list doc1 doc2))
         (idf-table (build-idf-table corpus)))
    ;; Check build-idf-table values.
    ;; Since there are 2 docs:
    ;; "scienc" appears in 2 docs. idf = ln(1 + 2/2) = ln(2) = 0.693...
    ;; "comput" appears in 1 doc. idf = ln(1 + 2/1) = ln(3) = 1.098...
    (test-assert "idf of scienc is less than idf of comput"
                 (< (hash-ref idf-table "scienc") (hash-ref idf-table "comput")))
    
    ;; Test compute-similarity (cosine similarity)
    (let* ((query '("comput" "scienc"))
           (sim1 (compute-similarity query doc1 idf-table))
           (sim2 (compute-similarity query doc2 idf-table)))
      (test-assert "similarity with doc1 is positive" (> sim1 0))
      (test-assert "similarity with doc1 is higher than doc2" (> sim1 sim2)))))

(test-end "test-nltk")
