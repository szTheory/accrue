defmodule AccrueAdmin.RouterTest.ProdLikeRouter do
  use Phoenix.Router

  import AccrueAdmin.Router

  accrue_admin("/ops", session_keys: [:admin_token], allow_live_reload: false)
end

defmodule AccrueAdmin.RouterTest.RootMountRouter do
  use Phoenix.Router

  import AccrueAdmin.Router

  accrue_admin("/", session_keys: [:admin_token], allow_live_reload: false)
end
