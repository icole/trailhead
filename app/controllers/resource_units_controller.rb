class ResourceUnitsController < ApplicationController
  before_action :set_resource_unit, only: [ :toggle_completion ]

  def toggle_completion
    if @resource_unit.completed?
      @resource_unit.uncomplete!
    else
      @resource_unit.complete!
    end

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back(fallback_location: root_path) }
    end
  end

  private

  def set_resource_unit
    @resource_unit = ResourceUnit.find(params[:id])
  end
end
