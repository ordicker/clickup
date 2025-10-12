;;; clickup.el --- clickup integration (unofficial)  -*- lexical-binding: t; -*-

;; Copyright (C) 2025  

;; Author:  <>
;; Maintainer:  <>
;; URL: 
;; Version: 0.1.0
;; Package-Requires: ((emacs "26.1"))
;; Keywords: clickup

;; This file is not part of GNU Emacs.

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program. If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; clickup integration (unofficial)
;;

;;; Code:

(require 'vtable) ;;TODO: necessary ?
(require 'plz)

(defun clickup/parse-task (task)
  "parse alist task from click api for vtable"
  (list
   ;; nested status
   (alist-get 'status (alist-get 'status task))
   (alist-get 'name task)
   (alist-get 'description task)
  ))

(defun clickup ()
  "show clickup tasks"
  (interactive)
  (progn
    (switch-to-buffer-other-window "*clickup*") ;; open new buffer or switch
    (let ((inhibit-read-only t))
      (erase-buffer)) ;; cleanup read only
    (let*
	((inhibit-read-only t)
	 (data (mapcar #'clickup/parse-task
		       (alist-get 'tasks
				  (plz 'get "https://api.clickup.com/api/v2/list/901510813027/task"
				    :headers `(("Authorization" . ,clickup_api)
					       ("accept" . "application/json"))
				    :as #'json-read))))
	 (table (make-vtable
		 :columns `((:name "status" :width 10)
			    (:name "name" :width 50)
			    (:name "description" :max-width 120))
		 :divider-width "2px"
		 :objects data
		 :insert nil))
	 )
	 
      (vtable-insert table)
      )
    (tabulated-list-mode)
    (vtable-revert-command))
  )

;; Happy coding! ;)

(provide 'clickup)
;;; clickup.el ends here
