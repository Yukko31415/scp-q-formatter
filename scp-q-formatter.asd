

(asdf:defsystem #:scp-q-formatter
  :version "0.7.7"
  :author "Yukko"
  :license "CC0"
  :depends-on (:alexandria :cl-scheme-like-syntax)
  :components ((:file "main"))
  :description "SCP財団問答部門のモック作成を簡単にするスクリプト"
  :build-operation "program-op"
  :build-pathname "scp-q-formatter"
  :entry-point "scp-q-formatter:main"
  :in-order-to ((test-op (test-op "scp-q-formatter/tests"))))


(asdf:defsystem #:scp-q-formatter/tests
  :depends-on (:scp-q-formatter :parachute)
  :serial t
  :components ((:file "test"))
  :perform (test-op (op c)
		    (unless (uiop:symbol-call :parachute :test :scp-q-formatter/tests)
		      (error "Tests failed"))))



















