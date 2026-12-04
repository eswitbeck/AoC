(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(ql:quickload :uiop)

(defparameter *f* (uiop:read-file-lines "./input"))

(defparameter *distances*
  (let ((s (make-hash-table :test #'equal)))
    (loop for c across "roygbv"
          for i = 0 then (1+ i)
          do (setf (gethash c s) i))
    s))

(let ((dist 0)
      (pos #\r))
  (loop for c across (car *f*)
        for i = (gethash c *distances*)
        for p = (gethash pos *distances*)
        do (progn
             ;; ugh. It's not quite right but I don't yet see the elegant form
             (setf dist (+ dist (mod (+ 6 (- i p) ) 6) (if (char= pos c) 6 0)))
             (setf pos c)))
  (format t "total distance: ~a~%" dist))

(let ((totals (make-hash-table :test #'equal))
      strings)
  (loop for c across (car *f*)
        when (null (gethash c totals))
          do (setf (gethash c totals) 0)
        end
        do (incf (gethash c totals)))
  (loop for c across "rvbgyo"
        when (not (null (gethash c totals)))
        do (push (make-string (gethash c totals) :initial-element c) strings))
  (let ((dist 0)
        (pos #\r))
    (loop for c across (apply #'concatenate (cons 'string (reverse strings)))
          for i = (gethash c *distances*)
          for p = (gethash pos *distances*)
          do (progn
               ;; ugh. It's not quite right but I don't yet see the elegant form
               (setf dist (+ dist (mod (+ 6 (- i p) ) 6) (if (char= pos c) 6 0)))
               (setf pos c)))
    (format t "total distance: ~a~%" dist)))
