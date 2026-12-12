

(asdf:defsystem :scp-q-formatter+t
  :version     (:read-file-form "VERSION.txt")
  :author      "Yukko31415"
  :license     "MIT"
  :depends-on  (:scp-q-formatter :try)
  :perform     (test-op (op c)
			(uiop:symbol-call :scp-q-formatter+t :main))
  :serial t
  :components
  ((:module "t"
    :components ((:file "package")
		 (:file "main")))))
