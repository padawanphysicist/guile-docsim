;;; (tests test-docsim) --- Test main docsim scoring.

(define-module (tests test-docsim)
  #:use-module (docsim docsim)
  #:use-module (srfi srfi-64)
  #:use-module (tests runner))

(test-runner-factory docsim:test-runner)

(test-begin "test-docsim")

(test-group "compute-scores"
  (let* ((paths '("documents"))
         ;; Query matching doc1.txt (space theme)
         (scores-space (compute-scores "Apollo Moon space exploration" paths))
         ;; Query matching doc2.txt (ocean theme)
         (scores-ocean (compute-scores "submarines oceanography biology" paths)))
    
    (test-assert "scores-space is not empty" (not (null? scores-space)))
    (test-assert "scores-ocean is not empty" (not (null? scores-ocean)))
    
    ;; The top result for space query should be doc1.txt
    (let ((top-space (car scores-space)))
      (test-assert "top space doc is doc1.txt"
                   (string-contains (car top-space) "doc1.txt"))
      (test-assert "top space score is positive"
                   (> (cdr top-space) 0.0)))
                   
    ;; The top result for ocean query should be doc2.txt
    (let ((top-ocean (car scores-ocean)))
      (test-assert "top ocean doc is doc2.txt"
                   (string-contains (car top-ocean) "doc2.txt"))
      (test-assert "top ocean score is positive"
                   (> (cdr top-ocean) 0.0)))))

(test-end "test-docsim")
