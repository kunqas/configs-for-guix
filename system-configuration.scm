(use-modules (gnu)
             (gnu packages admin)
             (gnu packages shells)
             (gnu services)
             (gnu services admin)
             (gnu services base)
             (gnu services desktop)
             (gnu services networking)
             (gnu services ssh)
             (gnu system privilege)
             (nongnu packages linux)
             (nongnu packages nvidia)
             (nongnu system linux-initrd)
             (nonguix transformations))

(define %my-os
  (operating-system
    (locale "en_US.utf8")
    (timezone "Asia/Yekaterinburg")
    (keyboard-layout (keyboard-layout "us" "altgr-intl"))
    (host-name "guix-system")

    (kernel linux)
    (initrd microcode-initrd)
    (firmware (list linux-firmware intel-microcode))

    (kernel-arguments 
      (cons* "nvidia-drm.modeset=1" 
             "nvidia-drm.fbdev=1"
             "intel_iommu=on"
             %default-kernel-arguments))

    (users (cons* (user-account
                    (name "kunqa")
                    (comment "Kunqa")
                    (group "users")
                    (home-directory "/home/kunqa")
                    (shell (file-append fish "/bin/fish"))
                    (supplementary-groups '("wheel" "netdev" "audio" "video" "input" "seat")))
                  %base-user-accounts))

    (packages (cons* opendoas fish %base-packages))

    (privileged-programs
      (cons* (privileged-program
               (program (file-append opendoas "/bin/doas"))
               (setuid? #t))
             %default-privileged-programs))

    (services
      (cons* (service openssh-service-type)
             (service dhcpcd-service-type)
             (service ntp-service-type)
             (service seatd-service-type)

             (simple-service 'nvidia-wayland-env session-environment-service-type
                             '(("GBM_BACKEND" . "nvidia-drm")
                               ("__GLX_VENDOR_LIBRARY_NAME" . "nvidia")
                               ("WLR_NO_HARDWARE_CURSORS" . "1")
                               ("XDG_SESSION_TYPE" . "wayland")
                               ("XDG_CURRENT_DESKTOP" . "river")))

             (simple-service 'doas-config etc-service-type
                             (list `("doas.conf" ,(plain-file "doas.conf" "permit nopass keepenv kunqa\n"))))

             (simple-service 'custom-substitutes guix-service-type
                             (guix-extension
                              (substitute-urls '("https://mirror.yandex.ru/guix/"
                                                 "https://bordeaux.guix.gnu.org"
                                                 "https://substitutes.nonguix.org"))
                              (authorized-keys
                               (list (plain-file "non-guix.pub"
                                                 "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))")))))

             (modify-services %base-services
               (mingetty-service-type config =>
                                      (if (string=? (mingetty-configuration-tty config) "tty1")
                                          (mingetty-configuration
                                            (inherit config)
                                            (auto-login "kunqa"))
                                          config)))))

    (bootloader (bootloader-configuration
                  (bootloader grub-efi-bootloader)
                  (targets (list "/boot/efi"))
                  (timeout 1)
                  (keyboard-layout keyboard-layout)))

    (swap-devices (list (swap-space
                          (target (file-system-label "guix-swap")))))

    (file-systems (cons* (file-system
                           (mount-point "/boot/efi")
                           (device (file-system-label "EFI"))
                           (type "vfat"))
                         (file-system
                           (mount-point "/")
                           (device (file-system-label "guix-root"))
                           (type "ext4"))
                         %base-file-systems))))

((nonguix-transformation-nvidia #:driver nvda-580) %my-os)
