// Mock of the `config` object SDDM injects from theme.conf at runtime.
//
// SDDM's `config` is a C++ object whose property names come straight from the INI
// (e.g. "ScreenWidth"), so they start with uppercase letters. A QML-declared
// property cannot begin with an uppercase letter, so the mock must be a plain JS
// object instead of a QtObject — JS object keys have no such restriction.
//
// SDDM exposes every value as a STRING; the components compare them as strings
// (e.g. config.FullBlur == "true"). Keep in sync with ../../theme.conf.
.pragma library

var values = {
    // General
    "ScreenWidth": "1920",
    "ScreenHeight": "1080",
    "ScreenPadding": "",
    "Font": "",
    "FontSize": "13",
    "KeyboardSize": "0.4",
    "RoundCorners": "20",
    "Locale": "",
    "HourFormat": "HH:mm:ss",
    "DateFormat": "dddd, d MMMM yyyy",
    "HeaderText": "",

    // Background
    "BackgroundPlaceholder": "",
    "Background": "Backgrounds/default",
    "BackgroundSpeed": "",
    "PauseBackground": "",
    "DimBackground": "0.0",
    "CropBackground": "true",
    "BackgroundHorizontalAlignment": "center",
    "BackgroundVerticalAlignment": "center",

    // Colors
    "HeaderTextColor": "#EB6D8A",
    "DateTextColor": "#EB6D8A",
    "TimeTextColor": "#EB6D8A",
    "FormBackgroundColor": "#24152A",
    "BackgroundColor": "#24152A",
    "DimBackgroundColor": "#24152A",
    "LoginFieldBackgroundColor": "#24152A",
    "PasswordFieldBackgroundColor": "#24152A",
    "LoginFieldTextColor": "#ffffff",
    "PasswordFieldTextColor": "#ffffff",
    "UserIconColor": "#FFC7D2",
    "PasswordIconColor": "#FFC7D2",
    "PlaceholderTextColor": "#FFC7D2",
    "WarningColor": "#343746",
    "LoginButtonTextColor": "#ffffff",
    "LoginButtonBackgroundColor": "#24152A",
    "SystemButtonsIconsColor": "#EB6D8A",
    "SessionButtonTextColor": "#EB6D8A",
    "VirtualKeyboardButtonTextColor": "#EB6D8A",
    "DropdownTextColor": "#ffffff",
    "DropdownSelectedBackgroundColor": "#EB6D8A",
    "DropdownBackgroundColor": "#3B393B",
    "HighlightTextColor": "#7B263C",
    "HighlightBackgroundColor": "#F7456B",
    "HighlightBorderColor": "#343746",
    "HoverUserIconColor": "#FFC7D2",
    "HoverPasswordIconColor": "#FFC7D2",
    "HoverSystemButtonsIconsColor": "#EB6D8A",
    "HoverSessionButtonTextColor": "#EB6D8A",
    "HoverVirtualKeyboardButtonTextColor": "#EB6D8A",

    // Form / blur
    "PartialBlur": "true",
    "FullBlur": "",
    "BlurMax": "32",
    "Blur": "",
    "HaveFormBackground": "false",
    "FormPosition": "left",

    // Virtual keyboard
    "VirtualKeyboardPosition": "center",

    // Interface behavior
    "HideVirtualKeyboard": "false",
    "HideSystemButtons": "false",
    "HideLoginButton": "false",
    "ForceLastUser": "true",
    "PasswordFocus": "true",
    "HideCompletePassword": "true",
    "AllowEmptyPassword": "false",
    "AllowUppercaseLettersInUsernames": "false",
    "BypassSystemButtonsChecks": "false",
    "RightToLeftLayout": "false",

    // Translation
    "TranslatePlaceholderUsername": "",
    "TranslatePlaceholderPassword": "",
    "TranslateLogin": "",
    "TranslateLoginFailedWarning": "",
    "TranslateCapslockWarning": "",
    "TranslateSuspend": "",
    "TranslateHibernate": "",
    "TranslateReboot": "",
    "TranslateShutdown": "",
    "TranslateSessionSelection": "",
    "TranslateVirtualKeyboardButtonOn": "",
    "TranslateVirtualKeyboardButtonOff": ""
};
