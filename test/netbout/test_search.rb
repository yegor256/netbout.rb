# frozen_string_literal: true

# SPDX-FileCopyrightText: Copyright (c) 2024-2026 Yegor Bugayenko
# SPDX-License-Identifier: MIT

require 'json'
require 'minitest/autorun'
require 'webmock/minitest'
require_relative '../../lib/netbout'

# Test of Search.
# Author:: Yegor Bugayenko (yegor256@gmail.com)
# Copyright:: Copyright (c) 2024-2026 Yegor Bugayenko
# License:: MIT
class TestSearch < Minitest::Test
  def test_post_and_search
    stub_request(:get, %r{\Ahttps://www\.netbout\.com/search\?}).to_return(
      body: JSON.generate(Array.new(10) { |i| { id: i + 1 } }), headers: { 'Content-Type' => 'application/json' }
    )
    inbox = Netbout::Inbox.new('test')
    found = []
    inbox.search.each do |m|
      found << m
      break if found.size > 42
    end
    assert_operator(found.size, :>, 20)
  end

  def test_search_message_fields
    stub_request(:get, 'https://www.netbout.com/search').with(
      query: { q: 'hello', limit: '10', offset: '0' }
    ).to_return(body: JSON.generate([{ id: 7, author: 'alice', text: 'hello' }]))
    stub_request(:get, 'https://www.netbout.com/search').with(
      query: { q: 'hello', limit: '10', offset: '1' }
    ).to_return(body: JSON.generate([]))
    stub_request(:get, 'https://www.netbout.com/flags/7').to_return(body: JSON.generate([{ name: 'important' }]))
    found = Netbout::Inbox.new('test').search('hello').to_a
    assert_equal(1, found.size)
    message = found.first
    assert_equal(7, message.id)
    assert_equal('alice', message.author)
    assert_equal('hello', message.text)
    assert_equal('important', message.flags.first['name'])
  end
end
