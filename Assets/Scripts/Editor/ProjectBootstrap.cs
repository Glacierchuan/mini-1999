using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.EventSystems;
using UnityEngine.SceneManagement;
using UnityEngine.UI;

namespace Mini1999.EditorTools
{
    /// <summary>
    /// Day 0 工程初始化：生成 Battle 场景骨架 + 统一的 Player 设置。
    /// 命令行调用：
    ///   Unity.exe -batchmode -quit -projectPath F:\Projects\Mini1999 \
    ///     -executeMethod Mini1999.EditorTools.ProjectBootstrap.Bootstrap
    /// </summary>
    public static class ProjectBootstrap
    {
        private const string ScenePath = "Assets/Scenes/Battle.unity";
        private const int RefWidth = 1920;
        private const int RefHeight = 1080;

        public static void Bootstrap()
        {
            ConfigurePlayer();
            CreateBattleScene();
            AssetDatabase.SaveAssets();
            AssetDatabase.Refresh();
            Debug.Log("[Bootstrap] 完成：Battle 场景 + Player 设置已就绪");
        }

        private static void ConfigurePlayer()
        {
            PlayerSettings.companyName = "Mini1999";
            PlayerSettings.productName = "Mini 1999";
            PlayerSettings.defaultScreenWidth = RefWidth;
            PlayerSettings.defaultScreenHeight = RefHeight;
            PlayerSettings.fullScreenMode = FullScreenMode.Windowed;
            PlayerSettings.resizableWindow = true;
            PlayerSettings.runInBackground = true;
            PlayerSettings.colorSpace = ColorSpace.Gamma;
        }

        private static void CreateBattleScene()
        {
            if (File.Exists(ScenePath))
            {
                Debug.Log("[Bootstrap] 场景已存在，跳过：" + ScenePath);
                AddToBuildSettings();
                return;
            }

            Directory.CreateDirectory(Path.GetDirectoryName(ScenePath) ?? "Assets/Scenes");

            Scene scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);

            // Main Camera：正交，0.5 单位 = 1 像素的整数倍缩放更友好
            GameObject camGo = new GameObject("Main Camera");
            camGo.tag = "MainCamera";
            Camera cam = camGo.AddComponent<Camera>();
            cam.orthographic = true;
            cam.orthographicSize = 5.4f;
            cam.clearFlags = CameraClearFlags.SolidColor;
            cam.backgroundColor = new Color32(0x14, 0x16, 0x1C, 0xFF);
            cam.transform.position = new Vector3(0f, 0f, -10f);
            camGo.AddComponent<AudioListener>();

            // Canvas：Screen Space - Overlay + 1920x1080 参考分辨率
            GameObject canvasGo = new GameObject("Canvas", typeof(Canvas), typeof(CanvasScaler), typeof(GraphicRaycaster));
            Canvas canvas = canvasGo.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;

            CanvasScaler scaler = canvasGo.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(RefWidth, RefHeight);
            scaler.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
            scaler.matchWidthOrHeight = 0.5f;

            // EventSystem
            new GameObject("EventSystem", typeof(EventSystem), typeof(StandaloneInputModule));

            // 占位根节点，Day 1 在这里挂 3 角色 + 1 敌人
            GameObject battleRoot = new GameObject("BattleRoot", typeof(RectTransform));
            battleRoot.transform.SetParent(canvasGo.transform, false);

            EditorSceneManager.MarkSceneDirty(scene);
            EditorSceneManager.SaveScene(scene, ScenePath);

            AddToBuildSettings();
            Debug.Log("[Bootstrap] 已生成 " + ScenePath);
        }

        private static void AddToBuildSettings()
        {
            EditorBuildSettings.scenes = new[]
            {
                new EditorBuildSettingsScene(ScenePath, true)
            };
        }
    }
}
