require "application_system_test_case"

class TranscationsTest < ApplicationSystemTestCase
  setup do
    @transcation = transcations(:one)
  end

  test "visiting the index" do
    visit transcations_url
    assert_selector "h1", text: "Transcations"
  end

  test "should create transcation" do
    visit transcations_url
    click_on "New transcation"

    click_on "Create Transcation"

    assert_text "Transcation was successfully created"
    click_on "Back"
  end

  test "should update Transcation" do
    visit transcation_url(@transcation)
    click_on "Edit this transcation", match: :first

    click_on "Update Transcation"

    assert_text "Transcation was successfully updated"
    click_on "Back"
  end

  test "should destroy Transcation" do
    visit transcation_url(@transcation)
    click_on "Destroy this transcation", match: :first

    assert_text "Transcation was successfully destroyed"
  end
end
