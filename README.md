# ox_lib

> **Enhanced by Dejvøxツ** - Version 3.30.6-redesigned

A FiveM library and resource implementing reusable modules, methods, and UI elements.

![](https://img.shields.io/github/downloads/overextended/ox_lib/total?logo=github)
![](https://img.shields.io/github/downloads/overextended/ox_lib/latest/total?logo=github)
![](https://img.shields.io/github/contributors/overextended/ox_lib?logo=github)
![](https://img.shields.io/github/v/release/overextended/ox_lib?logo=github)

---

## 🎨 Redesign by Dejvøxツ

This enhanced version of ox_lib includes significant improvements to **performance, error handling, visual design, and developer experience**. All changes maintain backward compatibility while adding robust features for production environments.

### 👀 Visual Showcase

Want to see the new design in action? Open `web/build/DESIGN_SHOWCASE.html` in your browser to explore:
- Modern color palette with professional gradients
- Enhanced toast notifications with glow effects
- Smooth animations and transitions
- Beautiful glassmorphism UI components
- And much more!

### ✨ What's New in the Redesigned Version

#### 🚀 Core System Improvements

**Enhanced Error Handling & Validation**
- Added comprehensive error messages with detailed context for faster debugging
- All critical errors now include resource name, error type, and suggested fixes
- Better Lua version validation with current version reporting
- Enhanced resource state validation with detailed status reporting

**Module Loading System Overhaul**
- Implemented intelligent module caching to reduce redundant file reads
- Added circular dependency detection to prevent infinite load loops
- Protected module execution with pcall to prevent crashes
- Automatic fallback to shared modules when context-specific modules fail
- Better error tracking and reporting for module load failures

#### ⚡ Performance Optimizations

**Cache System Enhancements**
- Smart cache value change detection (skips unchanged values)
- Improved memory management with automatic timeout tracking
- Protected cache function execution prevents crashes
- Better cache event handler management with error protection
- Cache timeout clearing to prevent memory leaks

**Interval System Improvements**
- Added interval count tracking for debugging
- Protected callback execution prevents server crashes
- Better validation for interval parameters
- Enhanced error messages for interval management
- Automatic cleanup of failed intervals

#### 🛡️ Robustness & Stability

**Error Protection**
- All callback functions now execute in protected mode (pcall)
- Cache event handlers wrapped in error protection
- Module loading failures handled gracefully with detailed logging
- Better validation for all function parameters

**Developer Experience**
- Comprehensive inline documentation
- Clearer code organization with section headers
- Better comments explaining complex logic
- Improved error messages guide developers to solutions
- Version tracking in fxmanifest (3.30.6-redesigned)

#### 📋 Code Organization

**fxmanifest.lua Restructure**
- Added clear section headers for better navigation
- Organized scripts by priority and purpose
- Inline comments explaining each configuration
- Better visual separation of script categories
- Credits and redesign information in header

**init.lua Enhancements**
- Clear section separators for different systems
- Enhanced comments throughout the codebase
- Better variable naming for clarity
- Logical grouping of related functionality

#### 🎨 Visual/UI Redesign

**Modern Color Palette**
- Professional gradient color scheme (Primary: Indigo #6366f1, Accent: Pink #ec4899)
- Enhanced status colors with glow effects (Success, Error, Warning, Info)
- Dark theme with carefully chosen background shades
- Consistent color usage across all UI elements

**Enhanced UI Components**
- Toast notifications with gradient backgrounds and shine animations
- Glassmorphism effects with backdrop blur on modals and panels
- Smooth hover effects with elevation changes on cards
- Modern button designs with ripple animations
- Enhanced form inputs with focus glow effects
- Custom scrollbars with gradient styling

**Animations & Transitions**
- Smooth slide-in animations for toasts
- Scale-in effects for modals and dialogs
- Progress bar with animated stripes
- Hover transformations on interactive elements
- Professional loading screen with spinner
- All transitions use cubic-bezier easing for smooth motion

**Branding & Polish**
- Persistent "Redesigned by Dejvøxツ" watermark
- Enhanced page title and metadata
- Custom loading screen with branding
- Colorful console branding messages
- Professional typography with Roboto font family
- Responsive design optimized for all screen sizes

**New Files Added**
- `web/build/assets/dejvox-theme.css` - Custom theme stylesheet
- `web/build/DESIGN_SHOWCASE.html` - Interactive design showcase page

### 🔧 Technical Improvements Summary

| Component | Improvements |
|-----------|-------------|
| **Module Loading** | Caching, circular dependency detection, fallback system, error recovery |
| **Error Handling** | Detailed messages, context information, pcall protection, better validation |
| **Cache System** | Change detection, memory management, timeout tracking, error protection |
| **Interval System** | Count tracking, protected callbacks, better validation, automatic cleanup |
| **Code Quality** | Documentation, organization, comments, maintainability |
| **UI/Visual Design** | Modern gradients, animations, glassmorphism, responsive design, branding |
| **User Experience** | Loading screen, toast effects, smooth transitions, accessibility features |

### 📝 Backward Compatibility

All enhancements maintain full backward compatibility with existing ox_lib implementations. Your scripts will work without modifications while benefiting from improved error handling and performance.

### 🙏 Credits

- **Original Author:** Overextended Team
- **Redesigned & Enhanced by:** Dejvøxツ
- **License:** LGPL-3.0-or-later

---

For guidelines to contributing to the project, and to see our Contributor License Agreement, see [CONTRIBUTING.md](./CONTRIBUTING.md)

For additional legal notices, refer to [NOTICE.md](./NOTICE.md).


## 📚 Documentation

https://overextended.dev/ox_lib

## 💾 Download

https://github.com/overextended/ox_lib/releases/latest/download/ox_lib.zip

## 📦 npm package

https://www.npmjs.com/package/@overextended/ox_lib

## 🖥️ Lua Language Server

- Install [Lua Language Server](https://marketplace.visualstudio.com/items?itemName=sumneko.lua) to ease development with annotations, type checking, diagnostics, and more.
- Install [cfxlua-vscode](https://marketplace.visualstudio.com/items?itemName=overextended.cfxlua-vscode) to add natives and cfxlua runtime declarations to LLS.
- You can load ox_lib into your global development environment by modifying workspace/user settings "Lua.workspace.library" with the resource path.
  - e.g. "c:/fxserver/resources/ox_lib"
