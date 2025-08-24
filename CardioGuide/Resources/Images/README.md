# EKG-Bilder für CardioGuide

Dieser Ordner enthält die EKG-Beispielbilder für die verschiedenen Pathologien.

## 📁 Ordnerstruktur

```
Images/
├── sinustachykardie_1.png
├── sinustachykardie_2.png
├── vorhofflimmern_1.png
├── vorhofflimmern_2.png
├── linksschenkelblock_1.png
├── rechtsschenkelblock_1.png
├── av_block_1.png
└── av_block_2.png
```

## 🎯 Namenskonvention

Die Bildnamen folgen dem Schema: `{pathologie_name}_{nummer}.png`

- **pathologie_name**: Kleingeschrieben, Umlaute ersetzt (ä→ae, ö→oe, ü→ue)
- **nummer**: Fortlaufende Nummer (1, 2, 3, ...)
- **Dateierweiterung**: .png (empfohlen für beste Qualität)

## 📋 Beispiele

| Pathologie | JSON imageNames | Dateiname |
|------------|----------------|-----------|
| Sinustachykardie | `["sinustachykardie_1", "sinustachykardie_2"]` | `sinustachykardie_1.png`, `sinustachykardie_2.png` |
| Vorhofflimmern | `["vorhofflimmern_1"]` | `vorhofflimmern_1.png` |
| Linksschenkelblock | `["linksschenkelblock_1"]` | `linksschenkelblock_1.png` |

## 🔧 Integration

Die Bilder werden automatisch von der `ImageManager`-Klasse geladen:

1. **Bundle-Bilder**: Statische Bilder im App Bundle (dieser Ordner)
2. **Documents-Bilder**: Dynamisch heruntergeladene Bilder
3. **Fallback**: Automatischer EKG-Platzhalter bei fehlenden Bildern

## 📱 Verwendung in der App

```swift
// Einzelnes Bild
PathologyImageView(imageName: "sinustachykardie_1")

// Mehrere Bilder (Carousel)
PathologyImageCarousel(imageNames: pathology.imageNames)
```

## 🎨 Bildanforderungen

- **Format**: PNG (empfohlen) oder JPG
- **Auflösung**: Mindestens 800x600px
- **Seitenverhältnis**: 16:9 oder 4:3 empfohlen
- **Dateigröße**: < 2MB pro Bild
- **Qualität**: Hohe Auflösung für klare EKG-Kurven

## 📝 Hinweise

- Bilder werden automatisch skaliert und zugeschnitten
- Fehlende Bilder zeigen einen EKG-Platzhalter
- Alle Bilder sollten vor App-Release hinzugefügt werden
- Bei neuen Pathologien: JSON `imageNames` Array entsprechend erweitern
