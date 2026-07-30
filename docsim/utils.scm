(define-module (docsim utils)
  #:use-module (ice-9 ftw)
  #:use-module (ice-9 exceptions)
  #:use-module (srfi srfi-1)
  #:use-module (ice-9 string-fun)
  #:use-module (ice-9 rdelim))

(define-public (list->hash-set lst)
  "Converte uma lista de strings para uma Hash Table usada como Set O(1)."
  (let ((table (make-hash-table 256))) ;; Tamanho pré-dimensionado para evitar re-hashings
    (for-each (lambda (item)
                (hash-set! table item #t))
              lst)
    table))

(define-public (read-file-content path)
  (guard (ex
          (else
           (display ex)
           (newline)))
    (call-with-input-file path read-string)))

(define (list-files-recursively start-dir)
  (define (enter? path stat result)
    (not (or
          ;; Ignora diretórios chamados ".git"
          (string=? (basename path) ".git")
          ;; Ignora ambientes virtuais do Python
          (string=? (basename path) ".venv")
          (string=? (basename path) "venv"))))
  (file-system-fold
   enter? ;; Decide se entra ou não em um diretório

   ;; 2. leaf - Executado para cada arquivo/folha encontrado
   (lambda (path stat result)
     (cons path result))

   ;; 3. down - Executado ao ENTRAR em um diretório
   (lambda (path stat result)
     result)

   ;; 4. up - Executado ao SAIR de um diretório
   (lambda (path stat result)
     result)

   ;; 5. skip - Executado para diretórios ignorados/pulados
   (lambda (path stat result)
     result)

   ;; 6. error - Tratamento de erros de acesso/permissão
   (lambda (path stat errno result)
     (format #t "Erro ao acessar ~a: ~a~%" path (strerror errno))
     result)

   ;; 7. Valor inicial do acumulador (lista vazia)
   '()

   ;; 8. Caminho inicial de busca
   start-dir))

(define-public (collect-files paths)
  "Coleta recursivamente todos os arquivos a partir das PATHS fornecidas."
  (concatenate (map list-files-recursively paths)))
