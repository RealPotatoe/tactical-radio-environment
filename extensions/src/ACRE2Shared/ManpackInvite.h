#pragma once
// Invites to a Manpack voice server (github.com/ZsombiiHUN/manpack), which a game server hands to its players:
// manpack://voice.example.com:24800?password=...&fingerprint=<64 hexadecimal digits>
//
// The link comes from the game server, so it is not to be trusted: whatever is not exactly such an invite is never
// given to Windows. Manpack itself asks the player before it joins.
//
// Standard library only, so the tests can use it without the game.

#include <cstddef>
#include <string>

namespace tre {

    // Removes what comes along when somebody copies the link out of a chat. False, with invite unchanged, unless the rest
    // is a complete invite.
    inline bool readManpackInvite(const std::string &text, const std::string &scheme, std::string &invite) {
        constexpr std::size_t kMaxLength = 1500;
        constexpr std::size_t kFingerprintLength = 64;
        static const std::string kDigits = "0123456789";
        static const std::string kHex = kDigits + "abcdefABCDEF";
        // Of the characters that a link can have, Manpack leaves only these as they are. No quotes or spaces, so the
        // link stays a single argument for the program that opens it.
        static const std::string kPlain = kHex + "ghijklmnopqrstuvwxyzGHIJKLMNOPQRSTUVWXYZ-%";
        static const std::string kAround = " \t\r\n<>`";

        const std::size_t first = text.find_first_not_of(kAround);
        if (first == std::string::npos) {
            return false;
        }
        const std::string link = text.substr(first, text.find_last_not_of(kAround) - first + 1);
        const std::string start = scheme + "://";
        if (link.size() > kMaxLength || link.compare(0, start.size(), start) != 0) {
            return false;
        }

        const std::size_t question = link.find('?');
        if (question == std::string::npos) {
            return false;
        }
        const std::string address = link.substr(start.size(), question - start.size());
        if (address.empty() || address.find_first_not_of(kPlain + ".:[]") != std::string::npos) {
            return false;
        }

        std::string rest = link.substr(question + 1);
        const std::string password = "password=";
        if (rest.compare(0, password.size(), password) == 0) {
            const std::size_t end = rest.find('&');
            if (end == std::string::npos
                || rest.substr(password.size(), end - password.size()).find_first_not_of(kPlain) != std::string::npos) {
                return false;
            }
            rest.erase(0, end + 1);
        }
        const std::string fingerprint = "fingerprint=";
        if (rest.size() != fingerprint.size() + kFingerprintLength || rest.compare(0, fingerprint.size(), fingerprint) != 0
            || rest.find_first_not_of(kHex, fingerprint.size()) != std::string::npos) {
            return false;
        }
        invite = link;
        return true;
    }
}
