(define-module (system x230)
  #:use-module (gnu)
  #:use-module (gnu services)
  #:use-module (gnu services networking)
  #:use-module (system common)
  #:export (x230-os))

(define x230-os
  (operating-system
    (inherit %common-operating-system)
    (host-name "thinkpad-x230")
    (kernel-arguments (cons* "resume=/dev/sda1" "quiet" %default-kernel-arguments))

    (bootloader (bootloader-configuration
                  (bootloader grub-bootloader)
                  (targets (list "/dev/sda"))
                  (timeout 1)
                  (keyboard-layout (operating-system-keyboard-layout %common-operating-system))))

    (file-systems (cons* (file-system
                           (mount-point "/")
                           (device (file-system-label "guix-root"))
                           (type "f2fs"))
                         %base-file-systems))

    (swap-devices (list (swap-space (target "/dev/sda1"))))

    (services
      (append (list (service wpa-supplicant-service-type)
                    (service network-manager-service-type)
                    (simple-service 'custom-substitutes guix-service-type
                                    (guix-extension
                                      (substitute-urls '("https://mirror.yandex.ru/guix/"
                                                        "https://bordeaux.guix.gnu.org")))))
              (operating-system-user-services %common-operating-system)))))
