(define-module (system rock4d)
  #:use-module (srfi srfi-1)
  #:use-module (gnu)
  #:use-module (gnu bootloader)
  #:use-module (gnu bootloader extlinux)
  #:use-module (gnu packages linux)
  #:use-module (guix gexp)
  #:use-module (guix build utils)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services networking)
  #:use-module (gnu services virtualization)
  #:use-module (system common)
  #:export (rock4d-os))

(define (rock4d-extlinux-conf config . args)
  (let ((base-conf (apply (bootloader-configuration-file-generator extlinux-bootloader)
                          config args)))
    (computed-file
     "extlinux.conf"
     (with-imported-modules '((guix build utils))
       #~(begin
           (use-modules (guix build utils))
           (copy-file #$base-conf #$output)
           (substitute* #$output
             (("FDTDIR ([^[:space:]]+)/lib/dtbs" _ prefix)
              (string-append "FDT " prefix "/lib/dtbs/rockchip/rk3576-rock-4d.dtb"))))))))

(define extlinux-noop-bootloader
  (bootloader
    (inherit extlinux-bootloader)
    (package #f)
    (configuration-file-generator rock4d-extlinux-conf)
    (installer #~(const #t))))

(define-public rock4d-os
  (operating-system
    (inherit %common-operating-system)
    (host-name "rock4d")
    (kernel linux-libre-arm64-generic)
    (kernel-arguments
     (list "console=ttyS0,1500000"
           "console=ttyFIQ0,1500000"
           "console=tty0"
           "video=HDMI-A-1:1280x720@60D"))
    (initrd-modules (list "phy-rockchip-naneng-combphy"))
    (bootloader
     (bootloader-configuration
       (bootloader extlinux-noop-bootloader)
       (targets '("/boot/extlinux"))))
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
      (remove (lambda (s)
                (eq? (service-kind s) qemu-binfmt-service-type))
              (operating-system-user-services %common-operating-system))))))

rock4d-os
