

(asdf:defsystem :scp-q-formatter+t
  :version     (:read-file-form "VERSION.txt")
  :author      "Yukko31415"
  :license     "MIT"
  :depends-on  (:scp-q-formatter :parachute)
  :perform     (test-op (op c)
			(unless (uiop:symbol-call :parachute :test :scp-q-formatter+t)
			  (error "Tests failed")))
  :serial t
  :components
  ((:module "t"
    :components ((:file "package")
		 (:file "main")))))
