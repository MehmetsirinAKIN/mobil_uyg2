#!/usr/bin/env python3
"""
Simple script to create a WordMaster app icon
This creates a basic PNG icon that can be used with flutter_launcher_icons
"""

try:
    from PIL import Image, ImageDraw, ImageFont
    import os
    
    # Create a 1024x1024 icon
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Background gradient (simplified as solid color)
    background_color = (74, 144, 226)  # #4A90E2
    draw.ellipse([50, 50, size-50, size-50], fill=background_color)
    
    # White book shape
    book_x, book_y = 200, 250
    book_w, book_h = 400, 500
    draw.rounded_rectangle([book_x, book_y, book_x+book_w, book_y+book_h], 
                          radius=30, fill=(255, 255, 255))
    
    # Colored dots for synonyms
    colors = [(255, 0, 0), (0, 0, 255), (0, 255, 0), (255, 165, 0)]  # Red, Blue, Green, Orange
    dot_y = 400
    dot_size = 30
    start_x = 300
    spacing = 60
    
    for i, color in enumerate(colors):
        x = start_x + i * spacing
        draw.ellipse([x, dot_y, x+dot_size, dot_y+dot_size], fill=color)
    
    # Save the icon
    icon_path = 'assets/icons/wordmaster_icon.png'
    os.makedirs(os.path.dirname(icon_path), exist_ok=True)
    img.save(icon_path, 'PNG')
    
    # Create foreground for adaptive icon (smaller version)
    fg_img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg_img)
    
    # Smaller book for foreground
    book_x, book_y = 300, 350
    book_w, book_h = 300, 350
    fg_draw.rounded_rectangle([book_x, book_y, book_x+book_w, book_y+book_h], 
                             radius=20, fill=(255, 255, 255))
    
    # Smaller colored dots
    dot_y = 480
    dot_size = 20
    start_x = 380
    spacing = 40
    
    for i, color in enumerate(colors):
        x = start_x + i * spacing
        fg_draw.ellipse([x, dot_y, x+dot_size, dot_y+dot_size], fill=color)
    
    fg_img.save('assets/icons/wordmaster_foreground.png', 'PNG')
    
    print("✅ WordMaster app icons created successfully!")
    print("📁 Created: assets/icons/wordmaster_icon.png")
    print("📁 Created: assets/icons/wordmaster_foreground.png")
    print("🚀 Run 'flutter pub run flutter_launcher_icons:main' to generate app icons")
    
except ImportError:
    print("❌ PIL (Pillow) not found. Creating simple placeholder...")
    
    # Create a simple text-based icon description
    with open('assets/icons/icon_description.txt', 'w') as f:
        f.write("""
WordMaster App Icon Description:
- Round icon with blue gradient background (#4A90E2)
- White book/card in center
- Four colored dots (red, blue, green, orange) representing synonyms
- Clean, modern design suitable for mobile app
- Size: 1024x1024 for high resolution

To create the actual icon:
1. Use any image editor (Photoshop, GIMP, Canva, etc.)
2. Create 1024x1024 canvas
3. Add blue gradient background
4. Add white rounded rectangle in center
5. Add four colored circles as described
6. Save as 'wordmaster_icon.png' in assets/icons/
7. Run: flutter pub run flutter_launcher_icons:main
        """)
    
    print("📝 Created icon description file")
    print("🎨 Please create the icon manually using the description in assets/icons/icon_description.txt")