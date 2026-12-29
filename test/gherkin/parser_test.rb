require_relative '../test_helper'

module GherkinRuby
  describe 'Feature parsing' do
    before do
      @scenario = """Feature: My Feature
  In order to do something #w000t peoeple
  As a developer
  I want to be happy #yeah

  # Attend people. This is going to be fun

  Background:
    Given something happens before anything else happens
    And more things happens before anything else happens
    # And I wipe the hard drive

  Scenario: something happens # yeah
    Given something happens
    Then something cooler happens

  @javascript @wip #@destroy
  Scenario: something else happens
    Given foo
    Then bar
"""

      parser  = GherkinRuby::Parser.new
      @result = parser.parse(@scenario)
    end

    it 'generates a nice tree' do
      _(@result).must_be_kind_of AST::Feature
      _(@result.line).must_equal 1
      _(@result.description).must_equal [
        "In order to do something",
        "As a developer",
        "I want to be happy"]

      background = @result.background
      _(background).must_be_kind_of AST::Background
      _(background.line).must_equal 8
      _(background.steps.first.keyword).must_equal 'Given'
      _(background.steps.first.name).must_equal 'something happens before anything else happens'
      _(background.steps.first.line).must_equal 9
      _(background.steps.last.keyword).must_equal 'And'
      _(background.steps.last.name).must_equal 'more things happens before anything else happens'
      _(background.steps.last.line).must_equal 10

      first_scenario = @result.scenarios.first
      _(first_scenario).must_be_kind_of AST::Scenario
      _(first_scenario.line).must_equal 13
      _(first_scenario.name).must_equal 'something happens'
      _(first_scenario.steps.first.keyword).must_equal 'Given'
      _(first_scenario.steps.first.name).must_equal 'something happens'
      _(first_scenario.steps.first.line).must_equal 14
      _(first_scenario.steps.last.keyword).must_equal 'Then'
      _(first_scenario.steps.last.name).must_equal 'something cooler happens'
      _(first_scenario.steps.last.line).must_equal 15

      last_scenario = @result.scenarios.last
      _(last_scenario).must_be_kind_of AST::Scenario
      _(last_scenario.line).must_equal 18
      _(last_scenario.name).must_equal 'something else happens'

      _(last_scenario.tags.first.name).must_equal 'javascript'
      _(last_scenario.tags.last.name).must_equal 'wip'

      _(last_scenario.steps.first.keyword).must_equal 'Given'
      _(last_scenario.steps.first.name).must_equal 'foo'
      _(last_scenario.steps.first.line).must_equal 19
      _(last_scenario.steps.last.keyword).must_equal 'Then'
      _(last_scenario.steps.last.name).must_equal 'bar'
      _(last_scenario.steps.last.line).must_equal 20
    end
  end
end
