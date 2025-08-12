require "test_helper"

class TracksControllerTest < ActionDispatch::IntegrationTest
  def setup
    @user = users(:one)
    @track = tracks(:ruby_track)
    sign_in @user
  end

  test "should get index" do
    get tracks_url
    assert_response :success
    assert_select "h1", "Learning Tracks"
  end

  test "should show user's tracks only" do
    get tracks_url
    assert_response :success
    
    # Should show user's tracks
    assert_select "h3", @track.name
    
    # Should not show other user's tracks
    other_track = tracks(:javascript_track)
    assert_select "h3", { text: other_track.title, count: 0 }
  end

  test "should get new" do
    get new_track_url
    assert_response :success
    assert_select "h1", "New Track"
  end

  test "should create track" do
    assert_difference('Track.count') do
      post tracks_url, params: { 
        track: { 
          name: "New Track", 
          notes: "A new learning track" 
        } 
      }
    end

    assert_redirected_to track_url(Track.last)
    
    new_track = Track.last
    assert_equal @user, new_track.user
    assert_equal "New Track", new_track.name
  end

  test "should not create track with invalid params" do
    assert_no_difference('Track.count') do
      post tracks_url, params: { 
        track: { 
          name: "", 
          notes: "Missing name" 
        } 
      }
    end

    assert_response :unprocessable_entity
    assert_select ".field_with_errors input[name='track[name]']"
  end

  test "should show track" do
    get track_url(@track)
    assert_response :success
    assert_select "h1", @track.name
    assert_select "text()", /#{@track.notes}/ if @track.notes
  end

  test "should not show other user's track" do
    other_track = tracks(:javascript_track)
    get track_url(other_track)
    assert_response :not_found
  end

  test "should get edit" do
    get edit_track_url(@track)
    assert_response :success
    assert_select "h1", "Edit Track"
    assert_select "input[value='#{@track.name}']"
  end

  test "should update track" do
    patch track_url(@track), params: { 
      track: { 
        name: "Updated Track", 
        notes: "Updated notes" 
      } 
    }
    assert_redirected_to track_url(@track)

    @track.reload
    assert_equal "Updated Track", @track.name
    assert_equal "Updated notes", @track.notes
  end

  test "should not update track with invalid params" do
    patch track_url(@track), params: { 
      track: { 
        name: "", 
        notes: "Empty name" 
      } 
    }
    assert_response :unprocessable_entity
    assert_select ".field_with_errors input[name='track[name]']"
    
    @track.reload
    assert_not_equal "", @track.name
  end

  test "should destroy track" do
    assert_difference('Track.count', -1) do
      delete track_url(@track)
    end

    assert_redirected_to tracks_url
  end

  test "should not destroy other user's track" do
    other_track = tracks(:javascript_track)
    
    assert_no_difference('Track.count') do
      delete track_url(other_track)
    end
    
    assert_response :not_found
  end

  test "should redirect to login when not authenticated" do
    sign_out
    get tracks_url
    assert_redirected_to new_session_path
  end

  test "should show track's resources" do
    get track_url(@track)
    assert_response :success
    
    @track.resources.each do |resource|
      assert_select "text()", /#{resource.title}/
    end
  end

  test "should show track's progress" do
    get track_url(@track)
    assert_response :success
    
    # Should show progress information if available
    if @track.progress_events.any?
      assert_select ".progress" # or whatever class shows progress
    end
  end

end