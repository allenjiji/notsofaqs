# Code Formatting Guide

This project uses industry-standard code formatting tools to ensure consistent code style across the entire codebase.

## Tools Used

### Ruby (Rails App)
- **RuboCop** with Rails Omakase configuration
- Configuration file: `apps/web-rails/.rubocop.yml`
- Auto-fixes indentation, string literals, spacing, and other style issues

### JavaScript/TypeScript/Vue (Frontend Apps)
- **Prettier** for code formatting
- Configuration files:
  - Root: `.prettierrc.json`
  - App-specific: `apps/*/.prettierrc.json`
- Formats JavaScript, TypeScript, Vue, JSON, and CSS files

## Formatting Commands

### Format All Code (Recommended)
Run the root-level script to format everything:
```bash
./scripts/format-all.sh
```

### Format Individual Apps

#### Ruby (Rails)
```bash
cd apps/web-rails
bundle exec rubocop -a
```

#### Frontend Apps
Each app has a format script:
```bash
cd apps/admin-dashboard && npm run format
cd apps/tenant-dashboard && npm run format
cd apps/hosted-chat && npm run format
cd apps/tenant-creation && npm run format
cd apps/landing-page && npm run format
```

## Formatting Standards

### Ruby
- 2-space indentation
- Double-quoted strings (unless escaping needed)
- Consistent module/class indentation
- Rails Omakase style guide

### JavaScript/TypeScript/Vue
- 2-space indentation
- Single quotes for strings
- No semicolons
- 100 character line width
- ES5 trailing commas
- LF line endings

## Pre-commit Hooks (Recommended)

Consider adding pre-commit hooks to automatically format code before commits. You can use tools like:
- `pre-commit` framework
- `husky` for npm projects
- Git hooks directly

## IDE Integration (Cursor/VS Code)

### Automatic Formatting
The workspace is configured for automatic formatting! When you open this project in Cursor (or VS Code):

1. **Install Recommended Extensions**: Cursor will prompt you to install recommended extensions, or you can install them manually:
   - Open Command Palette (`Cmd+Shift+P` / `Ctrl+Shift+P`)
   - Type "Extensions: Show Recommended Extensions"
   - Install all recommended extensions

2. **Format on Save**: Already enabled! Files will automatically format when you save:
   - **Ruby files** → Uses RuboCop
   - **JavaScript/TypeScript/Vue files** → Uses Prettier
   - **CSS/JSON files** → Uses Prettier

3. **Manual Formatting**:
   - `Shift+Option+F` (Mac) / `Shift+Alt+F` (Windows/Linux) to format current file
   - `Cmd+K Cmd+F` (Mac) / `Ctrl+K Ctrl+F` (Windows/Linux) to format selection

### Configuration Files
- `.vscode/settings.json` - Workspace settings for automatic formatting
- `.vscode/extensions.json` - Recommended extensions list

### Required Extensions
- **Prettier** (`esbenp.prettier-vscode`) - For JS/TS/Vue/CSS formatting
- **Ruby RuboCop** (`misogi.ruby-rubocop`) - For Ruby formatting
- **Volar** (`vue.volar`) - Vue.js language support
- **ESLint** (`dbaeumer.vscode-eslint`) - JavaScript linting

### RubyMine / IntelliJ
- Enable RuboCop integration in settings
- Enable Prettier integration for JavaScript/Vue files

## Continuous Integration

Formatting checks can be added to CI/CD pipelines:
- Run `rubocop` (without `-a`) to check Ruby formatting
- Run `prettier --check` to check frontend formatting

## Notes

- All formatting has been applied to the existing codebase
- Future code should follow these standards
- Format code before committing to maintain consistency
