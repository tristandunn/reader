# frozen_string_literal: true

module BlockRuns
  MERGED = { quote: :quote, quote_li: :quote, li: :list }.freeze

  QUOTED = { quote: :p, quote_li: :li }.freeze

  module_function

  # Combine a run of blocks into a single block.
  #
  # @param group [Array<Array>] Consecutive blocks of one kind.
  # @return [Array] A list or quote holding its members, or the lone block when its kind does not merge.
  def combine(group)
    case MERGED[group.first.first]
    when :list then [:list, group.map(&:last)]
    when :quote then [:quote, unquote(group)]
    else group.first
    end
  end

  # Merge the runs of quotes and list items in a list of blocks.
  #
  # @param blocks [Array<Array>] The blocks, each a kind followed by its markup.
  # @return [Array<Array>] The blocks, with each run as one block holding the markup of its members.
  def merge(blocks)
    blocks.chunk_while { |first, second| mergeable?(first, second) }.map { |group| combine(group) }
  end

  # Return whether two consecutive blocks belong in one run.
  #
  # @param first [Array] The earlier block.
  # @param second [Array] The later block.
  # @return [Boolean] Whether both kinds merge into the same kind of run.
  def mergeable?(first, second)
    MERGED.key?(first.first) && MERGED[first.first] == MERGED[second.first]
  end

  # Turn the members of a quote into the blocks shown inside it.
  #
  # @param group [Array<Array>] Consecutive quoted blocks.
  # @return [Array<Array>] The paragraphs and lists of the quote, in document order.
  def unquote(group)
    merge(group.map { |kind, markup| [QUOTED[kind], markup] })
  end
end
