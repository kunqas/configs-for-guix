(define-module (system common)
  #:use-module (gnu)
  #:use-module (gnu packages admin)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages shells)
  #:use-module (gnu services)
  #:use-module (gnu services admin)
  #:use-module (gnu services base)
  #:use-module (gnu services dbus)
  #:use-module (gnu services desktop)
  #:use-module (gnu services networking)
  #:use-module (gnu services ssh)
  #:use-module (gnu services virtualization)
  #:use-module (gnu system privilege)
  #:export (%common-operating-system))

(define %common-operating-system
  (operating-system
    (host-name "common")
    (locale "en_US.utf8")
    (timezone "Asia/Yekaterinburg")
    (keyboard-layout (keyboard-layout "us" "altgr-intl"))

    (bootloader (bootloader-configuration
                  (bootloader grub-bootloader)
                  (targets '("/dev/null"))))

    (file-systems (cons* (file-system
                           (mount-point "/")
                           (device "dummy")
                           (type "dummy"))
                         %base-file-systems))

    (users (cons* (user-account
                    (name "kunqa")
                    (comment "Kunqa")
                    (group "users")
                    (home-directory "/home/kunqa")
                    (shell (file-append fish "/bin/fish"))
                    (supplementary-groups '("wheel" "netdev" "audio" "video" "input" "seat")))
                  %base-user-accounts))

    (packages (cons* opendoas fish udisks udiskie %base-packages))

    (privileged-programs
      (cons* (privileged-program
               (program (file-append opendoas "/bin/doas"))
               (setuid? #t))
             %default-privileged-programs))

    (services
      (cons* (service openssh-service-type)
             (service ntp-service-type)
             (service seatd-service-type)
             (service dbus-root-service-type)
             (service udisks-service-type)
             (service qemu-binfmt-service-type
                      (qemu-binfmt-configuration
                        (platforms (lookup-qemu-platforms "arm" "aarch64"))))
             (simple-service 'doas-config etc-service-type
                             (list `("doas.conf" ,(plain-file "doas.conf" "permit keepenv kunqa\n"))))
             (modify-services %base-services
               (mingetty-service-type config =>
                                      (if (string=? (mingetty-configuration-tty config) "tty1")
                                          (mingetty-configuration
                                            (inherit config)
                                            (auto-login "kunqa"))
                                          config)))))))
