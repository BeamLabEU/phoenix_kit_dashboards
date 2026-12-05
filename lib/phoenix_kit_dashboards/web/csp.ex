defmodule PhoenixKitDashboards.Web.CSP do
  @moduledoc """
  The host's Content-Security-Policy nonces for the inline tags on this module's pages, read
  from core's `PhoenixKitWeb.CSP` (core 3.10.0, this module's floor): the `<style>` tags this
  module renders, and the `<style>` and `<script>` Leaf renders for a rich-text setting.

      <style nonce={PhoenixKitDashboards.Web.CSP.nonce(:style)}>

      <.live_component
        module={Leaf}
        script_nonce={PhoenixKitDashboards.Web.CSP.nonce(:script) || ""}
        style_nonce={PhoenixKitDashboards.Web.CSP.nonce(:style)}
      />

  `script_nonce` is a string to Leaf, `""` for none; `style_nonce` is `nil` for none.
  `style_nonce` is Leaf 0.13.5, and core 3.10.0 still admits older Leaf releases: through
  `<.live_component module={Leaf}>` an older Leaf ignores it, without a warning, and puts
  `script_nonce` on both tags. **Only through that form**: the function component
  `<.leaf_editor style_nonce={…}>` declares its attributes and warns on an older Leaf, which
  fails `--warnings-as-errors`.

  With no nonce configured on the host, `nonce/1` is `nil` and HEEx renders no attribute.
  Templates call this module rather than core's, so the one normalisation (an empty nonce
  reads as none) lives in one place.

  The views that other pages embed with `live_render/3` (`AdminHomeLive` in core's `/admin`,
  `ProjectDashboardLive` in the projects hub) are processes of their own on bare
  `Phoenix.LiveView`, so the live session's `on_mount` never runs for them. The page hands
  the nonces over in the embed session (core's `PhoenixKitWeb.CSP.nested_session/1`) and the
  view restores them with `on_mount PhoenixKitDashboards.Web.CSP`. The routed views
  (`use PhoenixKitWeb, :live_view`) get core's own `on_mount`.

  Inline event handlers (`onclick="…"`) cannot take a nonce: the module renders none.
  `test/csp_inline_tags_test.exs` enforces the nonces (on the module's own tags and on every
  Leaf render) and the absence of handlers.
  """

  @type kind :: :script | :style

  @doc "The page's nonce for `kind`, or `nil` when none is set."
  @spec nonce(kind) :: String.t() | nil
  def nonce(kind) when kind in [:script, :style] do
    case PhoenixKitWeb.CSP.nonce(kind) do
      value when is_binary(value) and value != "" -> value
      _ -> nil
    end
  end

  @doc false
  def on_mount(_arg, params, session, socket) do
    PhoenixKitWeb.CSP.on_mount(:default, params, session, socket)
  end
end
