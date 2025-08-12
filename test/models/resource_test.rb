require "test_helper"

class ResourceTest < ActiveSupport::TestCase
  test "should create valid resource" do
    resource = Resource.new(
      title: "Test Resource",
      external_url: "https://example.com/test",
      notes: "A test resource",
      track: tracks(:ruby_track)
    )
    assert resource.valid?
    assert resource.save
  end

  test "should require title" do
    resource = Resource.new(
      external_url: "https://example.com/test",
      track: tracks(:ruby_track)
    )
    assert_not resource.valid?
    assert_includes resource.errors[:title], "can't be blank"
  end

  test "should require track" do
    resource = Resource.new(
      title: "Test Resource",
      external_url: "https://example.com/test"
    )
    assert_not resource.valid?
    assert_includes resource.errors[:track], "must exist"
  end

  test "should have many resource units" do
    resource = resources(:ruby_basics)
    assert_respond_to resource, :resource_units
    assert resource.resource_units.include?(resource_units(:ruby_variables))
    assert resource.resource_units.include?(resource_units(:ruby_methods))
  end

  test "should have many plans" do
    resource = resources(:ruby_basics)
    assert_respond_to resource, :plans
    assert resource.plans.include?(plans(:ruby_plan))
  end

  test "should destroy dependent resource units when destroyed" do
    resource = resources(:ruby_basics)
    unit_count = resource.resource_units.count
    assert unit_count > 0
    
    assert_difference 'ResourceUnit.count', -unit_count do
      resource.destroy
    end
  end

  test "should parse course outline and create units" do
    resource = Resource.new(
      title: "Test Course",
      track: tracks(:ruby_track)
    )
    
    # Test the course outline parsing
    outline = "1. Introduction (30 min)\n2. Variables and Types (45 min)\n3. Control Flow (60 min)"
    units = resource.parse_course_outline(outline)
    
    assert_equal 3, units.length
    assert_equal "Introduction", units[0][:title]
    assert_equal 30, units[0][:duration_minutes]
    assert_equal "Variables and Types", units[1][:title]
    assert_equal 45, units[1][:duration_minutes]
  end

  test "should calculate total duration from resource units" do
    resource = resources(:ruby_basics)
    expected_duration = resource.resource_units.sum(:duration_minutes)
    assert_equal expected_duration, resource.total_duration_minutes
  end
end