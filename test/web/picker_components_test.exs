defmodule PhoenixKitDashboards.Web.PickerComponentsTest do
  @moduledoc "The pickers outside a form with a visible label: the size and the preview subject."

  use ExUnit.Case, async: false

  import Phoenix.LiveViewTest

  alias PhoenixKitDashboards.Layouts
  alias PhoenixKitDashboards.Schemas.Dashboard
  alias PhoenixKitDashboards.Web.BuilderComponents
  alias PhoenixKitDashboards.Web.SlotComponents

  test "layout_options/1 offers the fitting size first, then each size" do
    assert [{"Fits the screen", "auto"}, {"Computer", "l1"}, {"Wall", "x"}] =
             BuilderComponents.layout_options([
               %{"id" => "l1", "name" => "Computer"},
               %{"id" => "x", "name" => "Wall"}
             ])
  end

  test "a slot header's size picker is named and marks the chosen size" do
    dashboard = %Dashboard{
      uuid: "01890000-0000-7000-8000-000000000001",
      title: "Board",
      scope: "system",
      layout: [],
      config: %{"type" => "grid"}
    }

    %{"id" => last} = List.last(Layouts.layouts(dashboard))

    html =
      render_component(&SlotComponents.slot_header/1,
        slot: nil,
        dashboards: [dashboard],
        active_index: 0,
        tier: :everyone,
        active: dashboard,
        active_layout: last
      )

    picker = html |> LazyHTML.from_fragment() |> LazyHTML.query(~s(select[name="layout"]))

    assert LazyHTML.attribute(picker, "aria-label") == ["Layout"]

    assert picker |> LazyHTML.query("option[selected]") |> LazyHTML.attribute("value") == [last]
  end

  test "the preview bar's picker is named after its subject" do
    html =
      render_component(&BuilderComponents.preview_bar/1,
        kinds: ["projects.project"],
        context: %{}
      )

    assert html =~ ~s(aria-label="Pick a project")
  end
end
