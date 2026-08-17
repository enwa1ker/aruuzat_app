# Push to GitHub

Local git is initialized and committed. To publish:

## 1. Create repository on GitHub

Open: https://github.com/new

- **Repository name:** `aruuzat_app`
- **Visibility:** Public
- Do **not** add README, .gitignore, or license (already in repo)

## 2. Authenticate (one time)

```powershell
gh auth login
```

Choose: GitHub.com → HTTPS → Login with browser.

## 3. Push

```powershell
cd C:\Users\eakba\OneDrive\Desktop\aruuzat_app
git push -u origin main
```

Or create repo and push in one step:

```powershell
gh repo create aruuzat_app --public --source=. --remote=origin --push
```

After push, CI runs automatically at: https://github.com/enwa1ker/aruuzat_app/actions
