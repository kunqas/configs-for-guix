(define-module (system rock4d)
  #:use-module (gnu)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader grub)
  #:use-module (gnu packages linux)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services networking)
  #:use-module (system common)
  #:export (rock4d-os))

(define-public rock4d-os
  (operating-system
    (inherit %common-operating-system)
    (host-name "rock4d")
    (kernel linux-libre-arm64-generic)
    (kernel-arguments
     (list "console=ttyS0,1500000"
           "console=ttyFIQ0,1500000"
           "console=tty0"))
    (initrd-modules (list "phy-rockchip-naneng-combphy"))
    (bootloader
     (bootloader-configuration
       (bootloader grub-efi-removable-bootloader)
       (targets '("/boot/efi"))
       (keyboard-layout
        (operating-system-keyboard-layout %common-operating-system))))
    (file-systems
     (cons*
      (file-system
        (mount-point "/")
        (device (file-system-label "Guix_UFS"))
        (type "ext4"))
      %base-file-systems))
    (services
     (append
      (list
       (service wpa-supplicant-service-type)
       (service network-manager-service-type)
       (simple-service
        'custom-substitutes
        guix-service-type
        (guix-extension
         (substitute-urls
          '("https://mirror.yandex.ru/guix/"
            "https://bordeaux.guix.gnu.org"
            "https://ci.guix.gnu.org")))))
      (operating-system-user-services %common-operating-system)))))

rock4d-os
