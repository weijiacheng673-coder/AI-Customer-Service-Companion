# 安全待办（上线前必须处理）

> 现阶段（v1.0 本地原型/功能联调）暂不处理，留档避免以后忘记。**一旦这套系统要脱离本机、给你自己以外的人访问，下面这条必须先解决。**

## 后台管理接口目前零鉴权

`backend/app/core/security.py` 已经实现了鉴权基础设施（`get_current_active_user`、`require_admin`），但全代码库里**只有 `app/api/auth.py` 的 `/auth/me` 用到了它**。以下路由目前谁都能直接调，不需要登录、不需要 token：

- `app/api/admin.py` 挂载的 `/api/v1/admin/*`（人格管理、组卷发卷、知识库编辑、**Coze 工作流密钥/workflow_id 绑定**、业务线管理……）
- `app/api/builder.py` 挂载的 `/api/v1/admin/builder/*`
- `app/api/coze_practice.py` 挂载的 `/api/v1/coze-practice/*`
- `app/api/endpoints.py` 里学员端的练习/考试相关接口

（这不是推测——2026-07-31 这次部署联调全程没带过一次 token，上面这些接口全部调用成功过。）

## 关联问题：练习模块没接入真实登录态

`app/api/coze_practice.py` 里所有会话都写死绑定到 `MOCK_TRAINEE_ID = "mock_user"`，不管谁在用，数据全部堆到这一个假用户身上，没有按真实登录用户区分。根源和上面鉴权缺失是一回事——先把功能跑通，登录态还没接进去。

## 要修的话，大致工作量

1. `admin.py` / `builder.py` 的每个 `router` 加 `dependencies=[Depends(require_admin)]`（或按路由级别加 `Depends(get_current_active_user)`，看哪些真的需要 admin 角色、哪些学员登录就够）。
2. `coze_practice.py` 的 `/workflow/start` 等接口，把 `trainee_id=MOCK_TRAINEE_ID` 改成从 `Depends(get_current_active_user)` 拿到的真实用户 id，删掉 `_ensure_mock_user`。
3. 前端各页面确认请求都带上了 `Authorization: Bearer <token>`（`frontend/src/config/request.js` 的 axios 拦截器已经在做这件事，接口这边补上校验后应该能直接配合上，不需要大改前端）。
4. 顺带把 `SECRET_KEY`（目前 `.env` 里是占位值 `dev-local-secret-key-change-me`）换成真随机值，CORS 的 `allow_origins=["*"]`（`app/main.py`）收紧到实际域名。
