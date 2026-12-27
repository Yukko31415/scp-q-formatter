

(asdf:defsystem :scp-q-formatter+t
  :version     (:read-file-form "VERSION.txt")
  :author      "Yukko31415"
  :license     "CC0"
  :depends-on  (:scp-q-formatter :try)
  :perform     (test-op (op c)
			(uiop:symbol-call :scp-q-formatter+t :test))
  :serial t
  :components
  ((:module "t"
    :components ((:file "package")
		 (:file "main")))))

(cl:defpackage #:scp-q-foematter+t//package (:use))


