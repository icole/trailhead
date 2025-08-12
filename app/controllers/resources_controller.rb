class ResourcesController < ApplicationController
  before_action :set_track
  before_action :set_resource, only: [ :show, :edit, :update, :destroy ]

  def show
    @resource_units = @resource.resource_units.order(:position)
  end

  def new
    @resource = @track.resources.build
  end

  def create
    @resource = @track.resources.build(resource_params)

    if @resource.save
      if params[:resource_units_data].present?
        create_resource_units_from_import
      end
      redirect_to [ @track, @resource ], notice: "Resource created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @resource.update(resource_params)
      redirect_to [ @track, @resource ], notice: "Resource updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @resource.destroy
    redirect_to @track, notice: "Resource deleted successfully."
  end

  def import_preview
    @resource = @track.resources.build(resource_params_for_preview)
    @parsed_units = parse_course_outline(params[:resource][:course_outline])
    render :import_preview
  end

  private

  def set_track
    @track = Current.user.tracks.find(params[:track_id])
  end

  def set_resource
    @resource = @track.resources.find(params[:id])
  end

  def resource_params
    params.require(:resource).permit(:title, :provider, :external_url, :notes)
  end

  def resource_params_for_preview
    params.require(:resource).permit(:title, :provider, :external_url, :notes, :course_outline, :default_duration)
  end

  def parse_course_outline(text)
    return [] if text.blank?

    lines = text.strip.split("\n").map(&:strip).reject(&:blank?)
    units = []

    lines.each_with_index do |line, index|
      # Remove common numbering patterns
      clean_title = line.gsub(/^\d+[\.\)\-]\s*/, "")
                        .gsub(/^[•\-\*]\s*/, "")
                        .gsub(/^\w+\)\s*/, "")
                        .strip

      next if clean_title.blank?

      units << {
        title: clean_title,
        position: index + 1,
        duration_minutes: params[:resource][:default_duration]&.to_i,
        required: true
      }
    end

    units
  end

  def create_resource_units_from_import
    return unless params[:resource_units_data].is_a?(Array)

    params[:resource_units_data].each do |unit_data|
      next if unit_data[:title].blank? || unit_data[:delete] == "1"

      @resource.resource_units.create!(
        title: unit_data[:title],
        position: unit_data[:position].to_i,
        duration_minutes: unit_data[:duration_minutes]&.to_i,
        required: unit_data[:required] != "0"
      )
    end
  end
end
