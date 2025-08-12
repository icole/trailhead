require "test_helper"

class ResourcesControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:one)
    @track = tracks(:ruby_track)
    @resource = resources(:ruby_basics)
    sign_in @user
  end

  test "should get index" do
    get track_resources_url(@track)
    assert_response :success
    assert_select "h1", "Resources"
  end

  test "should get new" do
    get new_track_resource_url(@track)
    assert_response :success
    assert_select "h1", "Add Resource"
  end

  test "should create resource with URL" do
    assert_difference('Resource.count') do
      post track_resources_url(@track), params: {
        resource: {
          title: "New Resource",
          url: "https://example.com/new-resource",
          description: "A new learning resource"
        }
      }
    end

    assert_redirected_to track_resource_url(@track, Resource.last)
    
    new_resource = Resource.last
    assert_equal @track, new_resource.track
    assert_equal "New Resource", new_resource.title
  end

  test "should create resource with course outline" do
    course_outline = "1. Introduction (30 min)\n2. Basic Concepts (45 min)\n3. Advanced Topics (60 min)"
    
    assert_difference('Resource.count') do
      assert_difference('ResourceUnit.count', 3) do
        post track_resources_url(@track), params: {
          resource: {
            title: "Course with Units",
            description: "A course with multiple units",
            course_outline: course_outline,
            default_duration: 30
          }
        }
      end
    end

    new_resource = Resource.last
    assert_equal 3, new_resource.resource_units.count
    
    # Check units were created correctly
    units = new_resource.resource_units.order(:order_index)
    assert_equal "Introduction", units[0].title
    assert_equal 30, units[0].duration_minutes
    assert_equal "Basic Concepts", units[1].title
    assert_equal 45, units[1].duration_minutes
  end

  test "should preview import" do
    course_outline = "1. Lesson One (30 min)\n2. Lesson Two (45 min)"
    
    post import_preview_track_resources_url(@track), params: {
      resource: {
        title: "Preview Resource",
        course_outline: course_outline,
        default_duration: 30
      }
    }, as: :json
    
    assert_response :success
    
    response_data = JSON.parse(@response.body)
    assert_equal 2, response_data['units'].length
    assert_equal "Lesson One", response_data['units'][0]['title']
    assert_equal 30, response_data['units'][0]['duration_minutes']
  end

  test "should show resource" do
    get track_resource_url(@track, @resource)
    assert_response :success
    assert_select "h1", @resource.title
  end

  test "should show resource units" do
    get track_resource_url(@track, @resource)
    assert_response :success
    
    @resource.resource_units.each do |unit|
      assert_select "text()", /#{unit.title}/
    end
  end

  test "should get edit" do
    get edit_track_resource_url(@track, @resource)
    assert_response :success
    assert_select "h1", "Edit Resource"
    assert_select "input[value='#{@resource.title}']"
  end

  test "should update resource" do
    patch track_resource_url(@track, @resource), params: {
      resource: {
        title: "Updated Resource",
        description: "Updated description"
      }
    }
    assert_redirected_to track_resource_url(@track, @resource)

    @resource.reload
    assert_equal "Updated Resource", @resource.title
    assert_equal "Updated description", @resource.description
  end

  test "should destroy resource" do
    assert_difference('Resource.count', -1) do
      delete track_resource_url(@track, @resource)
    end

    assert_redirected_to track_url(@track)
  end

  test "should destroy resource units when resource is destroyed" do
    unit_count = @resource.resource_units.count
    assert unit_count > 0
    
    assert_difference('ResourceUnit.count', -unit_count) do
      delete track_resource_url(@track, @resource)
    end
  end

  test "should not access other user's resources" do
    other_track = tracks(:javascript_track)
    other_resource = resources(:js_fundamentals)
    
    get track_resource_url(other_track, other_resource)
    assert_response :not_found
  end

  test "should validate required fields" do
    assert_no_difference('Resource.count') do
      post track_resources_url(@track), params: {
        resource: {
          title: "",
          description: "Missing title"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_select ".field_with_errors input[name='resource[title]']"
  end

  test "should handle empty course outline gracefully" do
    assert_difference('Resource.count') do
      post track_resources_url(@track), params: {
        resource: {
          title: "Resource without units",
          description: "No course outline",
          course_outline: "",
          default_duration: 30
        }
      }
    end

    new_resource = Resource.last
    assert_equal 0, new_resource.resource_units.count
  end

  test "should parse various course outline formats" do
    outlines = [
      "Lesson 1: Introduction\nLesson 2: Basics",
      "- First topic (20 min)\n- Second topic (30 min)",
      "Module A (1 hour)\nModule B (45 minutes)"
    ]

    outlines.each do |outline|
      post import_preview_track_resources_url(@track), params: {
        resource: {
          title: "Test Resource",
          course_outline: outline,
          default_duration: 30
        }
      }, as: :json
      
      assert_response :success
      response_data = JSON.parse(@response.body)
      assert response_data['units'].length > 0
    end
  end

end