(define-module (home librewolf)
  #:use-module (gnu home services)
  #:use-module (guix gexp)
  #:use-module (ice-9 format)
  #:use-module (home colors)
  #:export (librewolf-home-service))

(define user-js-content
  (string-append
   "user_pref(\"toolkit.legacyUserProfileCustomizations.stylesheets\", true);\n"
   "user_pref(\"privacy.resistFingerprinting\", false);\n"
   "user_pref(\"privacy.resistFingerprinting.plugin_desc.expose_full_path\", true);\n"
   "user_pref(\"browser.display.use_system_colors\", false);\n"
   "user_pref(\"layout.css.prefers-color-scheme.content-override\", 0);\n"
   "user_pref(\"ui.systemUsesDarkTheme\", 1);\n"
   "user_pref(\"browser.theme.dark-privatewindows\", true);\n"
   "user_pref(\"privacy.clearOnShutdown.cookies\", false);\n"
   "user_pref(\"privacy.clearOnShutdown.offlineApps\", false);\n"
   "user_pref(\"identity.fxaccounts.enabled\", true);\n"
   "user_pref(\"browser.sessionstore.resume_session_from_runtime\", true);\n"
   "user_pref(\"privacy.resistFingerprinting.testGranularityMask\", 4);\n"
   "user_pref(\"browser.newtabpage.activity-stream.feeds.telemetry\", false);\n"
   "user_pref(\"browser.newtabpage.activity-stream.telemetry\", false);\n"
   "user_pref(\"browser.ping-centre.telemetry\", false);\n"
   "user_pref(\"datareporting.healthreport.service.enabled\", false);\n"
   "user_pref(\"datareporting.healthreport.uploadEnabled\", false);\n"
   "user_pref(\"datareporting.policy.dataSubmissionEnabled\", false);\n"
   "user_pref(\"datareporting.sessions.current.clean\", true);\n"
   "user_pref(\"devtools.onboarding.telemetry.logged\", false);\n"
   "user_pref(\"toolkit.telemetry.archive.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.bhrPing.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.firstShutdownPing.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.hybridContent.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.newProfilePing.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.prompted\", 2);\n"
   "user_pref(\"toolkit.telemetry.rejected\", true);\n"
   "user_pref(\"toolkit.telemetry.reportingpolicy.firstRun\", false);\n"
   "user_pref(\"toolkit.telemetry.shutdownPingSender.enabled\", false);\n"
   "user_pref(\"toolkit.telemetry.unified\", false);\n"
   "user_pref(\"toolkit.telemetry.unifiedIsOptIn\", false);\n"
   "user_pref(\"toolkit.telemetry.updatePing.enabled\", false);\n"
   "user_pref(\"browser.nova.enabled\", false);\n"
   "user_pref(\"browser.display.background_color\", \"" (c-raw 'bg) "\");\n"
   "user_pref(\"browser.anchor_color\", \"" (c-raw 'blue) "\");\n"
   "user_pref(\"browser.tabs.drawInTitlebar\", true);\n"
   "user_pref(\"browser.uidensity\", 1);\n"))

(define user-content-css
  (format #f "@-moz-document url(about:home), url(about:newtab), url(about:privatebrowsing) {
    body { background-color: ~a !important; }
    .search-wrapper .logo-and-wordmark { display: none !important; }
}

* {
    border-radius: 0 !important;
}
" (c-raw 'bg)))

(define user-chrome-css
  (format #f ":root {
    --window-colour:                ~a; 
    --secondary-colour:             ~a; 
    --inverted-colour:              ~a; 
    --uc-identity-color-blue:       ~a;
    --uc-identity-color-turquoise: ~a;
    --uc-identity-color-green:      ~a;
    --uc-identity-color-yellow:     ~a;
    --uc-identity-color-orange:     ~a;
    --uc-identity-color-red:        ~a;
    --uc-identity-color-pink:       ~a;
    --uc-identity-color-purple:     ~a;
    --urlbar-popup-url-color: var(--uc-identity-color-blue) !important;
    --uc-border-radius: 0px; 
    --uc-urlbar-width: 37.5vw;
    --uc-active-tab-width:   clamp(32px, 18vw, 220px);
    --uc-inactive-tab-width: clamp(32px, 15vw, 200px);
    --show-tab-close-button: none;  
    --show-tab-close-button-hover: -moz-inline-box; 
    --container-tabs-indicator-margin: 0px;
}
#main-window, 
#browser-sets, 
#tabbrowser-tabpanels, 
browser[type=\"content-primary\"],
#content-deck {
    background-color: var(--window-colour) !important;
}
#forward-button, #stop-button, #reload-button, #star-button, 
#urlbar-zoom-button, #reader-mode-button, 
#tracking-protection-icon-container, #identity-permission-box,
#pageActionButton, #page-action-buttons, .tab-secondary-label { 
    display: none !important; 
}
#PanelUI-button { display: -moz-inline-box !important;}
:root {
    --uc-theme-colour:                          var(--window-colour);
    --uc-hover-colour:                          var(--secondary-colour);
    --uc-inverted-colour:                       var(--inverted-colour);
    --button-bgcolor:                           var(--uc-theme-colour)    !important;
    --button-hover-bgcolor:                     var(--uc-hover-colour)    !important;
    --button-active-bgcolor:                    var(--uc-hover-colour)    !important;
    --toolbar-bgcolor:                          var(--uc-theme-colour)    !important;
    --toolbarbutton-hover-background:           var(--uc-hover-colour)    !important;
    --toolbarbutton-active-background:          var(--uc-hover-colour)    !important;
    --toolbarbutton-border-radius:              var(--uc-border-radius)   !important;
    --toolbarbutton-icon-fill:                  var(--uc-inverted-colour) !important;
    --lwt-toolbar-field-focus:                  var(--uc-theme-colour)    !important;
    --toolbar-field-focus-background-color:     var(--secondary-colour)   !important;
    --toolbar-field-color:                      var(--uc-inverted-colour) !important;
    --toolbar-field-focus-color:                var(--uc-inverted-colour) !important;
    --tabs-border-color:                        var(--uc-theme-colour)    !important;
    --tab-border-radius:                        var(--uc-border-radius)   !important;
    --lwt-text-color:                           var(--uc-inverted-colour) !important;
    --lwt-tab-text:                             var(--uc-inverted-colour) !important;
    --lwt-sidebar-background-color:             var(--uc-hover-colour)    !important;
    --lwt-sidebar-text-color:                   var(--uc-inverted-colour) !important;
    --arrowpanel-border-color:                  var(--uc-theme-colour)    !important;
    --arrowpanel-border-radius:                 var(--uc-border-radius)   !important;
    --arrowpanel-background:                    var(--uc-theme-colour)    !important;
    --arrowpanel-color:                         var(--inverted-colour)    !important;
    --autocomplete-popup-highlight-background: var(--uc-inverted-colour) !important;
    --autocomplete-popup-highlight-color:       var(--uc-theme-colour)    !important;
    --autocomplete-popup-hover-background:      var(--uc-hover-colour)    !important;
    --tab-block-margin: 2px !important;
}
#urlbar-background, #urlbar-input-container {
    border-radius: var(--uc-border-radius) !important;
}
window, #main-window, #toolbar-menubar, #TabsToolbar, #PersonalToolbar,
#navigator-toolbox, #sidebar-box, #nav-bar {
    -moz-appearance: none !important;
    border: none !important;
    box-shadow: none !important;
    background: var(--uc-theme-colour) !important;
}
#PersonalToolbar toolbarbutton:not(:hover),
#bookmarks-toolbar-button:not(:hover) { filter: grayscale(1) !important; }
.tabbrowser-tab > .tab-stack > .tab-background { 
    box-shadow: none !important;
    background: var(--uc-theme-colour) !important; 
    border-radius: var(--uc-border-radius) !important;
}
.tabbrowser-tab[selected] > .tab-stack > .tab-background { 
    background: var(--uc-hover-colour) !important; 
}
.tabbrowser-tab[selected] .tab-context-line {
    background-color: var(--uc-identity-color-turquoise) !important;
    height: 2px !important;
}
#nav-bar {
    border:     none !important;
    box-shadow: none !important;
    background: transparent !important;
}
#urlbar-background { 
    border: 1px solid var(--secondary-colour) !important; 
}
#urlbar[focused=\"true\"] > #urlbar-background {
    border: 1px solid var(--uc-identity-color-turquoise) !important;
}
/* Back button: left of the URL bar, square, same colours as the urlbar. */
#back-button {
    display: -moz-inline-box !important;
    margin: 0 4px 0 0 !important;
}
#back-button > .toolbarbutton-icon {
    background: var(--uc-theme-colour) !important;
    border: 1px solid var(--secondary-colour) !important;
    border-radius: var(--uc-border-radius) !important;
    fill: var(--uc-inverted-colour) !important;
    color: var(--uc-inverted-colour) !important;
}
#back-button:not([disabled]):hover > .toolbarbutton-icon {
    background: var(--uc-hover-colour) !important;
    border-color: var(--uc-identity-color-turquoise) !important;
}
#back-button[disabled] > .toolbarbutton-icon {
    opacity: 0.4 !important;
}
#navigator-toolbox {
    position: relative !important;
}
@media (min-width: 1000px) {  
    #nav-bar { 
        position: absolute !important;
        top: 0 !important;
        left: 0 !important;
        width: var(--uc-urlbar-width) !important;
        margin: 0 !important;
    }
    #TabsToolbar { 
        margin-left: var(--uc-urlbar-width) !important; 
        margin-right: 0 !important;
    } 
}
.identity-color-blue      { --identity-tab-color: var(--uc-identity-color-blue)      !important; --identity-icon-color: var(--uc-identity-color-blue)      !important; }
.identity-color-turquoise { --identity-tab-color: var(--uc-identity-color-turquoise) !important; --identity-icon-color: var(--uc-identity-color-turquoise) !important; }
.identity-color-green      { --identity-tab-color: var(--uc-identity-color-green)      !important; --identity-icon-color: var(--uc-identity-color-green)      !important; }
.identity-color-yellow    { --identity-tab-color: var(--uc-identity-color-yellow)     !important; --identity-icon-color: var(--uc-identity-color-yellow)     !important; }
.identity-color-orange    { --identity-tab-color: var(--uc-identity-color-orange)     !important; --identity-icon-color: var(--uc-identity-color-orange)     !important; }
.identity-color-red       { --identity-tab-color: var(--uc-identity-color-red)        !important; --identity-icon-color: var(--uc-identity-color-red)        !important; }
.identity-color-pink      { --identity-tab-color: var(--uc-identity-color-pink)       !important; --identity-icon-color: var(--uc-identity-color-pink)       !important; }
.identity-color-purple    { --identity-tab-color: var(--uc-identity-color-purple)     !important; --identity-icon-color: var(--uc-identity-color-purple)     !important; }
"
          (c-raw 'bg)
          (c-raw 'surface0)
          (c-raw 'fg)
          (c-raw 'blue)
          (c-raw 'cyan)
          (c-raw 'green)
          (c-raw 'yellow)
          (c-raw 'orange)
          (c-raw 'red)
          (c-raw 'magenta)
          (c-raw 'magenta)))

(define librewolf-profiles-ini
  "[Profile0]
Name=default
IsRelative=1
Path=default
Default=1

[General]
StartWithLastProfile=1
Version=2
")

(define librewolf-home-service
  (simple-service 'librewolf-config-service
                  home-files-service-type
                  `((".librewolf/profiles.ini"
                     ,(plain-file "profiles.ini" librewolf-profiles-ini))
                    (".librewolf/default/user.js"
                     ,(plain-file "user.js" user-js-content))
                    (".librewolf/default/chrome/userChrome.css"
                     ,(plain-file "userChrome.css" user-chrome-css))
                    (".librewolf/default/chrome/userContent.css"
                     ,(plain-file "userContent.css" user-content-css))

                    (".librewolf-sandbox/profiles.ini"
                     ,(plain-file "profiles-sandbox.ini" librewolf-profiles-ini))
                    (".librewolf-sandbox/default/user.js"
                     ,(plain-file "user-sandbox.js" user-js-content))
                    (".librewolf-sandbox/default/chrome/userChrome.css"
                     ,(plain-file "userChrome-sandbox.css" user-chrome-css))
                    (".librewolf-sandbox/default/chrome/userContent.css"
                     ,(plain-file "userContent-sandbox.css" user-content-css)))))
