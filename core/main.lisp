
(cl:in-package scp-q-formatter//main)



(defun format-questions (stream string)
  (let ((questions (parser:parse-qstring string)))
    (generator:with-header-and-footer stream
      (generator:with-question-html-printer (printer questions)
        (loop :for val := (printer stream)
              :while val
              :do (terpri stream)))
      (generator:with-js-block (stream)
        (generator:with-answer-data-printer (printer questions)
          (loop :for val := (printer stream)
                :while val))))))

;;;; ----
;; main


(defun make-new-pathname (pathname &aux (name (pathname-name pathname)))
  (flet ((new-pathname (num)
           (make-pathname :directory (pathname-directory pathname)
                          :name (format nil "~A_formatted~@[-~A~]" name num)
                          :type "txt")))
    (loop :for num :from 0
          :for var := nil :then num
          :for new := (new-pathname var)
          :if (not (file-exists-p new))
            :return new)))

(defun get-pathname-from-terminal ()
  (loop (handler-case
	    (return (progn (format t "~A" "ファイルパスを入力: ") (finish-output)
			   (truename (parse-namestring (string-trim '(#\space) (read-line))))))
	  (error () (format t "エラーが発生しました。もう一度入力してください。~%")))))


(defun main ()
  (let* ((pathname  (get-pathname-from-terminal)))
    (with-output-file (stream (make-new-pathname pathname)
			      :if-does-not-exist :create)
      (time (format-questions stream (input-string pathname)))))
  (quit))
















