# 🖼️ Images Required for Weazel News

## Required Images

### 1. Logo (logo.png)
- **Location**: `ui/logo.png`
- **Recommended Size**: 400x120 pixels
- **Format**: PNG with transparent background
- **Description**: Main Weazel News logo
- **Usage**: Camera overlay banner, article editor header

### 2. Breaking News GIF (breaking.gif) [Optional]
- **Location**: `ui/breaking.gif`
- **Recommended Size**: 200x50 pixels
- **Format**: GIF (animated)
- **Description**: Animated "Breaking News" or "Flash Info" text
- **Usage**: Camera overlay animation

## Where to Get Images

### Option 1: Create Your Own
Use any image editor (Photoshop, GIMP, Canva) to create:
- Red and white themed logo
- Include "WEAZEL NEWS" text
- Professional news channel style

### Option 2: Extract from GTA V
You can extract official Weazel News logos from GTA V:
1. Use OpenIV or similar tools
2. Look in texture files for Weazel News assets
3. Export as PNG

### Option 3: Find Stock Images
- Search for "news logo template"
- Use sites like:
  - Canva (free templates)
  - Flaticon (icons)
  - Freepik (vectors)

## Fallback

If images are not found:
- The HTML has `onerror="this.style.display='none'"`
- UI will still work without images
- Only text will be displayed

## Custom Styling

You can customize the camera overlay colors in `ui/style.css`:

```css
.camera-banner {
    background: linear-gradient(180deg, rgba(185, 0, 0, 0.95) 0%, ...);
    /* Change rgba(185, 0, 0, ...) to your color */
}
```

## Recommended Color Scheme

**Weazel News Official Colors:**
- Primary Red: `#B90000` / `rgb(185, 0, 0)`
- Dark Red: `#8B0000` / `rgb(139, 0, 0)`
- White: `#FFFFFF` / `rgb(255, 255, 255)`
- Black: `#000000` / `rgb(0, 0, 0)`

## Testing Images

1. Place your images in the `ui/` folder
2. Restart the resource: `/restart zweazelnews`
3. Test camera overlay: Use radial menu > Sortir Caméra
4. Test editor: Use radial menu > Publier Article

## Image Optimization

For better performance:
- Compress PNG files (use TinyPNG.com)
- Keep GIF file size under 500KB
- Use web-optimized formats

---

**Note**: The system will work without images, but having them greatly improves the visual experience!
