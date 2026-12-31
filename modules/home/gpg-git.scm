(define-module (home gpg-git)
  #:use-module (gnu)
  #:use-module (gnu home services)
  #:use-module (gnu packages gnupg)
  #:use-module (guix gexp)
  #:export (gpg-git-home-services))

(define gpg-git-home-services
  (list
   (simple-service 'gpg-agent-conf
                   home-files-service-type
                   `((".gnupg/gpg-agent.conf"
                      ,(mixed-text-file "gpg-agent.conf"
                                        "pinentry-program "
                                        (file-append pinentry-tty "/bin/pinentry-tty")
                                        "\ndefault-cache-ttl 600\n"
                                        "max-cache-ttl 7200\n"))))

   (simple-service 'git-gpg-integration
                   home-files-service-type
                   `((".config/git/config"
                      ,(plain-file "gitconfig" "
[user]
    name = kunqa
    email = kunqa@disroot.org
    signingkey = C2D63E18BBB1B7D3081BC95060975CF26015A54B

[commit]
    gpgsign = true

[url \"https://codeberg.org/\"]
    insteadOf = \"codeberg:\"
"))))))

