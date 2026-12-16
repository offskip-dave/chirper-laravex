defmodule Tests.Feature.ExampleTest do
  use Laravex.TestCase, async: false

  test "the application returns a successful response" do
    response = get("/")
    assert_status(response, 200)
    assert_see(response, "Chirper")
    assert_see(response, "Latest Chirps")
  end

  test "the health endpoint is up" do
    response = get("/up")
    assert_status(response, 200)
  end
end
