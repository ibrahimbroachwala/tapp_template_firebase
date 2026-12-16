# Store listings

The text of your App Store and Google Play listings, kept in git so changes are reviewed like code.
Upload with fastlane (screenshots are managed in the store consoles):

    bundle exec fastlane check_store          # check lengths, no upload
    bundle exec fastlane ios metadata         # App Store Connect
    bundle exec fastlane android metadata     # Google Play

| File | Store field | Limit |
|---|---|---|
| `ios/<locale>/name.txt` | App name | 30 |
| `ios/<locale>/subtitle.txt` | Subtitle | 30 |
| `ios/<locale>/description.txt` | Description | 4000 |
| `ios/<locale>/keywords.txt` | Keywords, comma-separated | 100 |
| `ios/<locale>/promotional_text.txt` | Promotional text (editable without a new version) | 170 |
| `ios/<locale>/support_url.txt`, `privacy_url.txt` | Support URL, privacy policy URL | |
| `ios/<locale>/release_notes.txt` | What's New (add it from the 2nd version on; the 1st can't have one) | 4000 |
| `ios/copyright.txt` | Copyright, e.g. `2026 Your Company` | |
| `android/<locale>/title.txt` | App name | 30 |
| `android/<locale>/short_description.txt` | Short description | 80 |
| `android/<locale>/full_description.txt` | Full description | 4000 |

**Languages:** add a folder per language, named with the store's locale code (`de-DE`, `fr-FR`, `es-ES`, `ar-SA`, …), with the same files. A file you leave out isn't changed in the store.

**Existing app?** Copy the current text from App Store Connect / the Play Console into these files first, so the first upload doesn't overwrite it with the placeholders.

Keys and setup: see the project README → Release builds → Store keys.
