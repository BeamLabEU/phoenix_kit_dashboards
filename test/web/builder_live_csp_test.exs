defmodule PhoenixKitDashboards.Web.BuilderCSPTest do
  # The Note widget's rich-text setting on a host with a nonce
  # Content-Security-Policy: the inline <style> and <script> Leaf renders carry
  # the page's nonces. The settings modal opens only on an event, so the nonces
  # reach the editor through the connected process: the live session and its
  # `on_mount`. Two different nonces, so each is seen to reach its own tag. Not
  # async: `csp_nonce_assign_key` is the application environment.
  use PhoenixKitDashboards.LiveCase, async: false

  alias PhoenixKitDashboards.Dashboards
  alias PhoenixKitDashboards.Web.BuilderLive

  # `PhoenixKitWeb.CSP` is newer than the module's core floor, and Leaf's
  # `style_nonce` newer than what that floor admits: the test that needs them is
  # skipped, visibly, where either is missing.
  @compile {:no_warn_undefined, PhoenixKitWeb.CSP}
  @core_csp? Code.ensure_loaded?(PhoenixKitWeb.CSP)
  @leaf_style_nonce? :style_nonce in Enum.map(
                       Leaf.__components__().leaf_editor.attrs,
                       & &1.name
                     )
  @missing Enum.filter(
             [
               !@core_csp? && "the installed core has no PhoenixKitWeb.CSP",
               !@leaf_style_nonce? && "the installed Leaf has no style_nonce"
             ],
             & &1
           )

  @editor "#pk-dash-set-body[phx-hook='Leaf']"

  setup do
    previous = Application.fetch_env(:phoenix_kit, :csp_nonce_assign_key)

    on_exit(fn ->
      case previous do
        {:ok, value} -> Application.put_env(:phoenix_kit, :csp_nonce_assign_key, value)
        :error -> Application.delete_env(:phoenix_kit, :csp_nonce_assign_key)
      end
    end)

    Application.delete_env(:phoenix_kit, :csp_nonce_assign_key)
    :ok
  end

  # A Note whose body is written, with its settings modal open. `session` is
  # what the host's live session adds (core's CSP nonces).
  defp open_note_settings(conn, session \\ %{}) do
    user = user_fixture()
    dashboard = fixture_dashboard(user.uuid)
    {:ok, dashboard} = Dashboards.add_widget(dashboard, "core.note")
    [%{"id" => id}] = dashboard.layout
    {:ok, dashboard} = Dashboards.configure_widget(dashboard, id, %{settings: %{"body" => "Hi"}})

    scope = fake_scope(user_uuid: user.uuid)

    conn =
      Plug.Test.init_test_session(
        conn,
        Map.put(session, "phoenix_kit_test_scope", scope)
      )

    {:ok, view, _html} = live(conn, "/en/admin/dashboards/#{dashboard.uuid}")
    view |> element("button[phx-click='open_settings'][phx-value-id='#{id}']") |> render_click()
    view
  end

  defp editor(view), do: view |> render() |> LazyHTML.from_fragment() |> LazyHTML.query(@editor)

  # The nonces of Leaf's own inline tags, one tag of each.
  defp leaf_nonces(view) do
    for tag <- ["style", "script"], into: %{} do
      tags = view |> editor() |> LazyHTML.query(tag)
      assert Enum.count(tags) == 1
      {tag, LazyHTML.attribute(tags, "nonce")}
    end
  end

  # Skips are per test, not module-level: the no-nonce test at the bottom is
  # the backwards-compat check and must run on the floor versions too (an old
  # core / old Leaf is exactly where it matters).
  if @missing != [], do: @tag(skip: Enum.join(@missing, "; "))

  test "the editor carries the page's script and style nonces", %{conn: conn} do
    Application.put_env(:phoenix_kit, :csp_nonce_assign_key, %{
      script: :script_nonce,
      style: :style_nonce
    })

    # What the host's own plug does, and core's live session hands over.
    session =
      Phoenix.ConnTest.build_conn()
      |> Plug.Conn.assign(:script_nonce, "script-n0nce")
      |> Plug.Conn.assign(:style_nonce, "style-n0nce")
      |> PhoenixKitWeb.CSP.live_session()

    view = open_note_settings(conn, session)

    assert leaf_nonces(view) == %{"style" => ["style-n0nce"], "script" => ["script-n0nce"]}
    # Leaf's `style="…"` attributes, which such a policy blocks, moved aside.
    assert view |> editor() |> LazyHTML.attribute("data-leaf-style") != []
    assert view |> editor() |> LazyHTML.attribute("style") == []
  end

  if not @core_csp?, do: @tag(skip: "the installed core has no PhoenixKitWeb.CSP")

  test "the page restores the nonces with core's on_mount" do
    ids = Enum.map(BuilderLive.__live__().lifecycle.mount, & &1.id)
    assert {PhoenixKitWeb.CSP, :default} in ids
  end

  test "without a nonce the editor renders with the same settings as before", %{conn: conn} do
    view = open_note_settings(conn)

    assert leaf_nonces(view) == %{"style" => [""], "script" => [""]}
    assert view |> editor() |> LazyHTML.attribute("data-leaf-style") == []
    assert view |> editor() |> LazyHTML.attribute("style") != []

    assert view |> editor() |> LazyHTML.attribute("data-initial-markdown") == ["Hi"]
    assert view |> editor() |> LazyHTML.attribute("data-height") == ["240px"]
    assert view |> editor() |> LazyHTML.attribute("data-debounce") == ["400"]
    assert view |> editor() |> LazyHTML.attribute("data-mode") == ["hybrid"]
  end
end
