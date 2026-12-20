
(in-package scp-q-formatter+t)







(deftest test-all ()
  ;; Bind *PACKAGE* so that names of tests printed have package names,
  ;; and M-. works on them in Slime.
  (let ((*package* (find-package :common-lisp))
        (*print-case* :upcase)
        (*print-indentation* 2)
        (*print-duration* nil)
        (*print-compactly* nil)
        (*print-parent* t)
        (*print-backtrace* t)
        (*defer-describe* nil)
        (*rerun-context* nil))))


(defun test (&key (debug nil) (print 'unexpected) (describe 'unexpected))
  (let ((try::*allow-nested-try* t)
        ;; Bind *PACKAGE* so that names of tests printed have package
        ;; names, and M-. works on them in Slime.
        (*package* (find-package :common-lisp))
        (*print-compactly* t)
        (*print-parent* nil)
        (*defer-describe* t))
    (warn-on-tests-not-run ((find-package :scp-q-formatter+t))
      (print (try 'test-all :debug debug :print print :describe describe)))))













