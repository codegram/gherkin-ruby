require_relative '../test_helper'
require 'ostruct'

class MyVisitor
  def visit_MyNode(my_node)
    my_node.elements
  end
end

class MyNode < GherkinRuby::AST::Node
  attr_reader :elements
  def initialize(name, elements)
    @name     = name
    @elements = elements
  end
end

module GherkinRuby
  module AST
    describe Node do
      it 'is visitable' do
        my_node = MyNode.new('My Node', ['foo', 'bar', 'baz'])
        visitor = MyVisitor.new

        _(my_node.accept(visitor)).must_equal ['foo', 'bar', 'baz']
      end
    end

    [Feature, Scenario, Tag].each do |node|
      describe node do
        it 'is a Node' do
          _(node.ancestors).must_include Node
        end

        it 'has a line' do
          instance = node.new("Name")
          _(instance.name).must_equal 'Name'
          _(instance).must_respond_to :line
        end
      end
    end

    describe Feature do
      it 'is Enumerable' do
        tags = ['-foo', '-bar']
        background = ['foo', 'bar']
        elements = ['+foo', '+bar']

        instance = Feature.new("My feature", elements, tags, background )
        _(instance.tags.each.to_a).must_equal ['-foo', '-bar']
        _(instance.background.each.to_a).must_equal ['foo', 'bar']
        _(instance.each.to_a).must_equal ['+foo', '+bar']
      end
    end

    describe Scenario do
      before do
        @steps = [
          OpenStruct.new(line: 4),
          OpenStruct.new(line: 5),
        ]
      end

      it 'is Enumerable' do
        instance = Scenario.new("Name", @steps)
        _(instance.each.to_a).must_equal @steps
      end

      it 'has tags' do
        tags  = ['javascript', 'wip']

        instance = Scenario.new("Name", @steps, tags)
        _(instance.tags).must_equal tags
      end
    end

    describe Background do
      before do
        @steps = [
          OpenStruct.new(line: 4),
          OpenStruct.new(line: 5),
        ]
      end

      it 'is a Node' do
        _(Background.ancestors).must_include Node
      end

      it 'is Enumerable' do
        instance = Background.new(@steps)
        _(instance.each.to_a).must_equal @steps
      end

      describe 'when there are background steps' do
        it 'records line' do
          instance = Background.new(@steps)
          instance.pos("file", 3)
          _(instance.line).must_equal 3
        end
      end

      describe 'otherwise' do
        it 'does not' do
          instance = Background.new([])
          _(instance.line).must_be_nil
        end
      end
    end

    describe Step do
      it 'is a Node' do
        _(Step.ancestors).must_include Node
      end

      it 'has a line' do
        instance = Step.new("Name", 'Given')
        instance.pos("file", 2)
        _(instance.name).must_equal 'Name'
        _(instance.keyword).must_equal 'Given'
        _(instance.line).must_equal 2
      end
    end
  end
end
