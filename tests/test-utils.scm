;;; (tests test-utils) --- Test utility functions.

(define-module (tests test-utils)
  #:use-module (docsim utils)
  #:use-module (srfi srfi-64)
  #:use-module (tests runner))

(test-runner-factory docsim:test-runner)

(test-begin "test-utils")

;; Test list->hash-set
(test-group "list->hash-set"
  (let ((stop-hash (list->hash-set '("the" "a" "an"))))
    (test-assert "contains 'the'" (hash-ref stop-hash "the"))
    (test-assert "contains 'a'" (hash-ref stop-hash "a"))
    (test-assert "contains 'an'" (hash-ref stop-hash "an"))
    (test-assert "does not contain 'hello'" (not (hash-ref stop-hash "hello" #f)))))

;; Test read-file-content
(test-group "read-file-content"
  (test-equal "reads file content correctly"
              "docsim:test-runner"
              (let* ((content (read-file-content "tests/runner.scm"))
                     ;; Let's search for some expected substring
                     (has-substring? (string-contains content "docsim:test-runner")))
                (if has-substring? "docsim:test-runner" "not-found"))))

;; Test collect-files
(test-group "collect-files"
  (let ((files (collect-files '("tests/documents"))))
    (test-assert "finds files in documents dir" (not (null? files)))
    ;; Check that it includes test files or mock files if they exist
    ))

(test-end "test-utils")
