using System.IO;
using UnityEditor;
using UnityEngine;

public static class NightMartImporter
{
    [MenuItem("Tools/Small Hours/Import Night Mart kit")]
    public static void ImportKit()
    {
        string root = EditorUtility.OpenFolderPanel("Select the extracted Night Mart kit", "", "");
        if (string.IsNullOrEmpty(root)) return;
        string sprites = Path.Combine(root, "assets", "png", "1x");
        if (!Directory.Exists(sprites) || !File.Exists(Path.Combine(root, "catalog.json")))
        {
            EditorUtility.DisplayDialog("Night Mart", "Choose the directory containing catalog.json.", "OK");
            return;
        }
        string edition = File.Exists(Path.Combine(sprites, "fixtures", "chiller_lit.png")) ? "Complete" : "Starter";
        string dest = "Assets/SmallHours/NightMart/" + edition;
        CopyFiles(sprites, dest + "/Sprites", "*.png");
        CopyFiles(Path.Combine(root, "audio"), dest + "/Audio", "*.wav");
        CopyFiles(Path.Combine(root, "assets", "backgrounds"), dest + "/Backgrounds", "*.jpg");
        AssetDatabase.Refresh();
        foreach (string file in Directory.GetFiles(dest, "*", SearchOption.AllDirectories))
        {
            if (!file.EndsWith(".png") && !file.EndsWith(".jpg")) continue;
            var importer = AssetImporter.GetAtPath(file.Replace('\\', '/')) as TextureImporter;
            if (importer == null) continue;
            importer.textureType = TextureImporterType.Sprite;
            importer.spriteImportMode = SpriteImportMode.Single;
            importer.spritePixelsPerUnit = 100;
            importer.alphaIsTransparency = true;
            importer.mipmapEnabled = false;
            var settings = new TextureImporterSettings();
            importer.ReadTextureSettings(settings);
            settings.spriteAlignment = (int)SpriteAlignment.BottomCenter;
            importer.SetTextureSettings(settings);
            importer.SaveAndReimport();
        }
        EditorGUIUtility.PingObject(AssetDatabase.LoadAssetAtPath<DefaultAsset>(dest));
    }

    private static void CopyFiles(string from, string to, string pattern)
    {
        foreach (string file in Directory.GetFiles(from, pattern, SearchOption.AllDirectories))
        {
            string target = Path.Combine(to, file.Substring(from.Length + 1));
            Directory.CreateDirectory(Path.GetDirectoryName(target));
            File.Copy(file, target, true);
        }
    }
}
