# 云端小一 · Cloud Yi

本地预览请打开 public/index.html。发布需要 Git、GitHub CLI、Node 22 或更高版本以及免费的 GitHub 和 Render 账号。请在 Windows 电脑上解压，右键「发布网站.ps1」选择用 PowerShell 运行。脚本会在确认后创建公开仓库，上传站点并打开 Render。登录后只选择免费静态站点，核对服务名称，等待平台给出实际的 onrender.com 网址。若遇付费提示请停止。
 
Open public/index.html for a local preview. Publishing requires Git, GitHub CLI, Node 22 or later, and free GitHub and Render accounts. Extract on Windows and run 发布网站.ps1 with PowerShell. After confirmation, it creates a public repository, pushes the site, and opens Render. Choose the free static site only and wait for the assigned onrender.com address. Stop at any payment prompt.

若需要手动配置，选择 Static Site，连接仓库，构建命令为 node build.cjs，发布目录为 public。仓库需启用 Issues。投稿图片与文字均公开，切勿提交密码或个人资料。管理员检查投稿授权和图片内容后，将 PNG 放入 public/liveries/机型代码/作品名__作者.png 并提交到 main。只接受 2048 × 3072 的 PNG。不要合并陌生人提交的程序。更新后自动生成目录。将完整项目文件夹留在本地，避免在 public 中放入私人物品。

For manual setup, connect the repository as a Static Site with build command node build.cjs and publish directory public. Enable Issues. Submissions are public. Do not include secrets or personal details. After reviewing permissions and content, the maintainer adds the 2048 × 3072 PNG at public/liveries/MODEL/TITLE__AUTHOR.png and commits to main. Do not merge untrusted code. The catalog rebuilds on deployment. Keep personal files out of public.
