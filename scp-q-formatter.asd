

(asdf:defsystem :scp-q-formatter
  :version    (:read-file-form "VERSION.txt")
  :author     "Yukko"
  :license    "CC0"
  :depends-on (:alexandria :cl-scheme-like-syntax)
  :description "SCP財団問答部門のモック作成を簡単にするスクリプト"
  :build-operation "program-op"
  :build-pathname "scp-q-formatter"
  :entry-point "scp-q-formatter:main"
  :in-order-to ((test-op (test-op "scp-q-formatter+t")))

  :components
  ((:module "src"
    :components ((:file "package")
		 (:file "error")
		 (:file "generator")
		 (:file "core")))))






















