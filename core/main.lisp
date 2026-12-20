


(in-package scp-q-formatter//main)



(defun format-questions (stream string)
  (let ((questions (parser:parse-qstring string)))
    (generator:with-header-and-footer stream
      (loop :for q :in questions
            :for num :from 1
            :do (class:with-question-slots (state options ans) q
                  (declare (ignore ans))
                  (generator:print-question-html stream
                                                 :number num
                                                 :statement state
                                                 :options options))
                (terpri stream) (terpri stream))
      (generator:with-js-block (stream)
        (loop :for q :in questions
              :for q-num :from 1
              :do (class:with-question-slots (state opt ans) q
                    (declare (ignore state))
                    (generator:print-answer-data stream
                                                 :question-num q-num
                                                 :answer-num ans
                                                 :options opt)))))))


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
      (format-questions stream (string (input-string pathname)))))
  (quit))
















