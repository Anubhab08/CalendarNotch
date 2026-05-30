import CoreText
import Foundation

enum FontRegistration {
    static func registerBundledFonts() {
        let extensions = ["otf", "ttf"]
        let subdirectories: [String?] = ["Fonts", "Resources/Fonts", nil]

        for ext in extensions {
            for subdirectory in subdirectories {
                guard let urls = Bundle.main.urls(forResourcesWithExtension: ext, subdirectory: subdirectory) else {
                    continue
                }
                for url in urls {
                    var error: Unmanaged<CFError>?
                    CTFontManagerRegisterFontsForURL(url as CFURL, .process, &error)
                }
            }
        }
    }
}
