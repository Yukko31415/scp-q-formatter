

(asdf:defsystem #:scp-q-formatter
  :version "0.7.7"
  :author "Yukko"
  :license "CC0"
  :depends-on (:alexandria :cl-scheme-like-syntax)
  :description "SCP財団問答部門のモック作成を簡単にするスクリプト"
  :build-operation "program-op"
  :build-pathname "scp-q-formatter"
  :entry-point "scp-q-formatter:main"
  :in-order-to ((test-op (test-op "scp-q-formatter/tests")))

  :components
  ((:module "src"
    :components ((:file "package")
		 (:file "error")
		 (:file "generator")
		 (:file "core")))))


(asdf:defsystem #:scp-q-formatter/test
  :depends-on (:scp-q-formatter :parachute)
  :serial t
  :perform (test-op (op c)
		    (unless (uiop:symbol-call :parachute :test :scp-q-formatter/tests)
		      (error "Tests failed")))

  :components
  ((:module "tests"
    :components ((:file "package")
		 (:file "main")))))



















