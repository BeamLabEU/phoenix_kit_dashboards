defmodule PhoenixKitDashboards.Web.AdminHomeLiveTest do
  @moduledoc """
  The dashboard half of core's `/admin`, embedded with `live_render/3`: it
  renders the board placed for everyone, reports nothing when the place is
  empty, and — skipping the live session's `on_mount` like every embedded
  view — restores the page's CSP nonces from its embed session.
  """
  use PhoenixKitDashboards.LiveCase, async: false

  alias PhoenixKitDashboards.Dashboards
  alias PhoenixKitDashboards.Placements
  alias PhoenixKitDashboards.Web.AdminHomeLive

  @slot "core.admin_home"

  setup do
    start_supervised!({Phoenix.PubSub, name: PhoenixKit.PubSub})

    on_exit(fn ->
      PhoenixKit.Settings.update_setting_with_module("dashboards_placements", "{}", "dashboards")
    end)

    :ok
  end

  defp mount_home(conn, viewer, extra_session \\ %{}) do
    live_isolated(conn, AdminHomeLive,
      session: Map.merge(%{"locale" => "en", "current_user_uuid" => viewer.uuid}, extra_session)
    )
  end

  defp place_shared_board do
    owner = user_fixture()

    {:ok, board} =
      Dashboards.create(%{title: "Company home", scope: "system", owner_user_uuid: owner.uuid})

    {:ok, _} = Placements.put(@slot, %{"audience" => "everyone", "dashboard_uuid" => board.uuid})
    board
  end

  test "an empty place renders no board", %{conn: conn} do
    {:ok, _view, html} = mount_home(conn, user_fixture())
    refute html =~ "<style"
  end

  test "the page's CSP nonce in the embed session lands on the inline <style> tags",
       %{conn: conn} do
    place_shared_board()

    {:ok, _view, html} =
      mount_home(conn, user_fixture(), %{"phoenix_kit_csp_nonces" => %{"style" => "st-home-1"}})

    assert html =~ "<style"

    if Code.ensure_loaded?(PhoenixKitWeb.CSP) and
         function_exported?(PhoenixKitWeb.CSP, :nonce, 1) do
      assert html =~ ~s(<style nonce="st-home-1">)
      refute html =~ "<style>"
    else
      # A core before 3.10.0 has no nonce support: the tags render as before.
      assert html =~ "<style>"
      refute html =~ "nonce="
    end
  end
end
