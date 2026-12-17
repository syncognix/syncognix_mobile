# Syncognix 2.0 · Google Play artwork · V3

Open **index.html** in a browser. Select a device, then Campaign, UI only or Compare. Compare shows previous V2 artwork beside V3. Open a new image for the full-size JPEG. Each device has eight ordered stories. Use one sequence per device in Play Console.

| Folder | Dimensions in pixels | Presentation |
| --- | --- | --- |
| Phone | 2160 × 3840 | Portrait |
| Tablet-7 | 2160 × 3840 | Portrait |
| Tablet-10 | 3840 × 2160 | Landscape |
| Chromebook | 3840 × 2160 | Landscape |
| Foldable | 3000 × 3000, 3600 × 2700, 2160 × 3456 | Square and wide inner screens, portrait cover |
| Android-XR | 3840 × 2400 | Flat Android window |
| Android-XR-Console | 3840 × 2160 | 16:9 UI-only exports uploaded to Play Console |

## Choosing the assets

- **Campaign** includes promotional mockups with reconstructed glass highlights. Each feature comes from the corresponding app view. Some highlights replace the original row in place. Use this set for marketing and creative review.
- **Clean** is the UI-only set for Play review. Google recommends avoiding device imagery and omitting extra text on large screens. These exports preserve screen proportions and use matching background insets to fit each canvas.
- **feature-1024x500.png** goes in the feature graphic field. **listing.csv** contains English descriptions, file paths, dimensions, byte counts and SHA-256 hashes. The screenshot checks covered JPEG decoding, dimensions, ratios, uniqueness, file weight and RGB channels. Each screenshot is below 8 MB.
- Confirm pricing and availability of any live services before a production listing update. For foldables, capture and verify against the Android Emulator profiles specified in Play guidance before submission. Keep all three aspect ratios in the sequence.

## Artwork and capture notes

The campaign uses Inter at weight 620 with −0.058 em tracking, onyx #0F1212, deep teal #08735B and mint #9ACBB9 sampled from Syncognix.com. The Flutter app retains its own Roboto and Material typography. Screens were rendered from mobile commit f3eb1c4 in a Flutter test harness at multiple logical viewport sizes. Project and ticket records are fictional. No forms were submitted. No customer data appears in the examples.

Phones, tablets and foldables use custom hardware illustrations with metal edges, camera details and simulated system indicators. The notebook, headset, portrait and architectural artwork use generated studio imagery. The illustrations represent no particular hardware model or endorsement. XR shows the flat Android application. These graphics have not been hardware-certified or submitted to Google Play.

[Google Play asset requirements](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) · [Android capture profiles](https://developer.android.com/google/play/requirements/screenshots-android-cli)
