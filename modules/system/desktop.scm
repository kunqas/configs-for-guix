(define-module (system desktop)
  #:use-module (gnu)
  #:use-module (gnu services)
  #:use-module (gnu services base)
  #:use-module (gnu services linux)
  #:use-module (gnu services networking)
  #:use-module (nongnu packages linux)
  #:use-module (nongnu packages nvidia)
  #:use-module (nongnu system linux-initrd)
  #:use-module (nongnu services nvidia)
  #:use-module (system common)
  #:export (desktop-os))

(define desktop-os
  (operating-system
    (inherit %common-operating-system)
    (host-name "guix-system")
    (kernel linux)
    (initrd microcode-initrd)
    (firmware (list linux-firmware intel-microcode))
    (kernel-arguments
      (cons* "modprobe.blacklist=nouveau"
             "rd.driver.blacklist=nouveau"
             "nvidia-drm.modeset=1"
             "intel_iommu=on"
             %default-kernel-arguments))

    (bootloader (bootloader-configuration
                  (bootloader grub-efi-bootloader)
                  (targets (list "/boot/efi"))
                  (timeout 1)
                  (keyboard-layout (operating-system-keyboard-layout %common-operating-system))))

    (file-systems (cons* (file-system
                           (mount-point "/boot/efi")
                           (device (file-system-label "EFI"))
                           (type "vfat"))
                         (file-system
                           (mount-point "/")
                           (device (file-system-label "guix-root"))
                           (type "ext4"))
                         %base-file-systems))

    (swap-devices (list (swap-space (target (file-system-label "guix-swap")))))

    (services
      (append (list (service dhcpcd-service-type)
                    (service nvidia-service-type)
                    (service kernel-module-loader-service-type
                             '("nvidia"
                               "nvidia_modeset"
                               "nvidia_drm"
                               "nvidia_uvm"))
                    (simple-service 'nvidia-wayland-env session-environment-service-type
                                    '(("GBM_BACKEND" . "nvidia-drm")
                                      ("__GLX_VENDOR_LIBRARY_NAME" . "nvidia")
                                      ("WLR_NO_HARDWARE_CURSORS" . "1")
                                      ("XDG_SESSION_TYPE" . "wayland")
                                      ("XDG_CURRENT_DESKTOP" . "river")))
                    (simple-service 'custom-substitutes guix-service-type
                                    (guix-extension
                                      (substitute-urls '("https://mirror.yandex.ru/guix/"
                                                        "https://bordeaux.guix.gnu.org"
                                                        "https://substitutes.nonguix.org"))
                                      (authorized-keys
                                        (list (plain-file "non-guix.pub"
                                                          "(public-key (ecc (curve Ed25519) (q #C1FD53E5D4CE971933EC50C9F307AE2171A2D3B52C804642A7A35F84F3A4EA98#)))"))))))
              (operating-system-user-services %common-operating-system)))))

