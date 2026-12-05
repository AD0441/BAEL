# Projects, vaults and keys

[Español](PROJECTS.md)

## Create in your folder

In **Options → Projects and vaults → Choose folder…**, select a default destination. Then choose **Create project…**, enter its name and select **Choose location…**. The macOS panel lets you choose a folder and a readable filename, such as `Teaching survey 2026.bael`.

The file contains the encrypted vault. Its name is visible in Finder and can be searched like other files in that folder. Bael cannot guarantee immediate Spotlight indexing for every provider or volume. The key is kept in this Mac’s Keychain, not alongside the vault.

## Continue after reopening

Home shows **Recent projects**. Select one or use **Open vault…** (`⌘O`); the panel starts in the configured folder. Opening a project enters Restore. Open the Excel/text file with tokens and prepare restoration there. Switch to Protect to prepare more data with that vault.

## Find an earlier vault

Select **Find earlier projects…** in Home or Options. This explicit lookup inspects up to 50 vaults from the earlier private folder and asks Keychain for their keys to display recognizable names. macOS may request authorization. When a name cannot be read, the filename remains available so opening it can show a specific error. The lookup does not move files or replace the active session.

After opening the correct vault, choose **Vault → Change name or location…**, also available in Options. Select a readable filename and destination. Bael verifies the new copy before removing the source, preserving its key and mappings. An existing destination vault is never overwritten.

Changing only the default folder does **not move** existing projects. Show in Finder locates the folder or open vault.

## Distinguish the keys

- **Vault key:** managed automatically in macOS Keychain; normally no manual copying or entry is needed.
- **Recovery key:** shown when creating a `.baelbackup` backup. Keep it separately; it is used when importing that backup in another installation or recovering its contents.

Moving a `.bael` file does not transport its key to another Mac. Use an encrypted backup and its recovery key for that. The original Excel does not replace the vault’s token dictionary.

Recents contain local names, paths and dates to identify projects, not keys or original cells. Avoid unnecessary personal information in visible project names.
