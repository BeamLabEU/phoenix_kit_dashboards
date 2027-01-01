defmodule PhoenixKitDashboards.Web.PlacesLiveTest do
  @moduledoc """
  The "Show it here" form on the Places screen: its labels name their fields,
  and what was picked survives a re-render.
  """

  use PhoenixKitDashboards.LiveCase, async: false

  alias PhoenixKit.ModuleRegistry
  alias PhoenixKitDashboards.Placements

  @slot_key "core.admin_home"
  @form "form[phx-submit=place]"

  setup %{conn: conn} do
    registered? = PhoenixKitDashboards in ModuleRegistry.all_modules()
    unless registered?, do: :ok = ModuleRegistry.register(PhoenixKitDashboards)
    PhoenixKitDashboards.enable_system()

    on_exit(fn ->
      unless registered?, do: ModuleRegistry.unregister(PhoenixKitDashboards)
      PhoenixKitDashboards.Registry.refresh()
    end)

    board =
      fixture_dashboard(nil, %{title: "Company board", scope: "system", owner_user_uuid: nil})

    scope =
      fake_scope(
        user_uuid: user_fixture().uuid,
        roles: ["Employee"],
        permissions: ["dashboards", "dashboards.manage"]
      )

    {:ok, view, _html} = live(put_test_scope(conn, scope), "/en/admin/dashboards/places")
    render_click(view, "open", %{"slot" => @slot_key})

    %{view: view, board: board}
  end

  defp pick(view, params), do: view |> element(@form) |> render_change(params)

  defp selected?(view, name, value),
    do: has_element?(view, ~s(#{@form} select[name="#{name}"] option[value="#{value}"][selected]))

  test "every label names its field", %{view: view} do
    pick(view, %{"audience" => "role"})

    for {field, tag} <- [
          {"audience", "select"},
          {"role", "select"},
          {"priority", "input"},
          {"dashboard", "select"}
        ] do
      id = "place-#{@slot_key}-#{field}"
      assert has_element?(view, ~s(#{@form} label[for="#{id}"]))
      assert has_element?(view, ~s(#{@form} #{tag}[id="#{id}"]))
    end
  end

  test "switching the audience keeps the picked dashboard", %{view: view, board: board} do
    pick(view, %{"audience" => "everyone", "dashboard_uuid" => board.uuid})
    pick(view, %{"audience" => "role", "dashboard_uuid" => board.uuid})

    assert selected?(view, "audience", "role")
    assert selected?(view, "dashboard_uuid", board.uuid)
  end

  test "a refusal keeps what was picked", %{view: view, board: board} do
    picked = %{"audience" => "role", "dashboard_uuid" => board.uuid}
    pick(view, %{"audience" => "role"})
    pick(view, Map.merge(picked, %{"role_uuid" => "", "priority" => "7"}))

    assert view |> element(@form) |> render_submit() =~ "Pick a role."

    assert selected?(view, "dashboard_uuid", board.uuid)
    assert has_element?(view, ~s(#{@form} input[name="priority"][value="7"]))
    assert Placements.for_slot(@slot_key) == []
  end

  test "placing a dashboard empties the form for the next one", %{view: view, board: board} do
    pick(view, %{"audience" => "everyone", "dashboard_uuid" => board.uuid})
    view |> element(@form) |> render_submit()

    assert [%{"dashboard_uuid" => placed}] = Placements.for_slot(@slot_key)
    assert placed == board.uuid
    refute selected?(view, "dashboard_uuid", board.uuid)
  end

  test "opening the form again starts it afresh", %{view: view, board: board} do
    pick(view, %{"audience" => "everyone", "dashboard_uuid" => board.uuid})
    render_click(view, "close", %{})
    render_click(view, "open", %{"slot" => @slot_key})

    refute selected?(view, "dashboard_uuid", board.uuid)
  end
end
