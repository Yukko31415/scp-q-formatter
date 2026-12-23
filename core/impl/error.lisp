
(cl:in-package scp-q-formatter//error.impl)


(define-condition question-parse-time-error (error)
  ((line :reader parse-error-line :initarg :line))
  (:documentation "問題をパースした際に問題を通知するエラー"))




(define-condition unmatch-question-number (error) ()
  (:report (lambda (c s) (declare (ignore c)) (format s "選択肢番号が適切ではありません。")))
  (:documentation "選択肢の数字が不一致の際に通知されるエラー"))

(define-condition too-few-options (error) ()
  (:report (lambda (c s) (declare (ignore c)) (format s "選択肢は必ず2つ以上必要です。")))
  (:documentation "選択肢が1つだけしかない場合に通知されるエラー"))

(define-condition invalid-answer-number (error)
  ((answer-number :reader answer-number :initarg :answer-number))
  (:report (lambda (c s) (format s "~A は無効な解答番号です。" (answer-number c))))
  (:documentation "無効な解答選択肢があった場合に通知されるエラー")
  ;; (>= 1 n max-question-number)
  )

(define-condition invalid-question-sentence (error)
  ((sentence :reader question-sentence :initarg :sentence))
  (:report (lambda (c s) (format s "\"~A\"は無効な文章です。" (question-sentence c))))
  (:documentation "無効な問題文があった場合に通知されるエラー"))
