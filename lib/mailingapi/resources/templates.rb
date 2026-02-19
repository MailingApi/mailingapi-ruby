# frozen_string_literal: true

module Mailingapi
  module Resources
    class Templates
      def initialize(client)
        @client = client
      end

      # List all templates
      #
      # @param options [Hash] Pagination and filter options
      # @option options [Integer] :page Page number (default: 1)
      # @option options [Integer] :per_page Items per page (default: 20, max: 100)
      # @option options [String] :status Filter by status (active, draft, archived)
      # @option options [String] :search Search by name or description
      # @return [Hash] Paginated list of templates
      #
      # @example List all templates
      #   client.templates.list
      #
      # @example Search templates
      #   client.templates.list(search: "welcome")
      def list(**options)
        params = {}

        params[:page] = options[:page] if options[:page]
        params[:per_page] = options[:per_page] if options[:per_page]
        params[:status] = options[:status] if options[:status]
        params[:search] = options[:search] if options[:search]

        @client.get("/v1/templates", params)
      end

      # Get a specific template by ID
      #
      # @param id [String] Template ID
      # @return [Hash] Template details
      #
      # @example Get template details
      #   client.templates.get("tmpl_xxx")
      def get(id)
        @client.get("/v1/templates/#{id}")
      end

      # Create a new template
      #
      # @param name [String] Template name
      # @param options [Hash] Template options
      # @option options [String] :subject Email subject (can include variables)
      # @option options [String] :html HTML body content
      # @option options [String] :text Plain text body content
      # @option options [String] :description Template description
      # @option options [Hash] :default_data Default template variables
      # @option options [String] :status Template status (active, draft)
      # @return [Hash] Created template
      #
      # @example Create a simple template
      #   client.templates.create(
      #     "Welcome Email",
      #     subject: "Welcome, {{name}}!",
      #     html: "<h1>Hello {{name}}</h1><p>Welcome to our service!</p>"
      #   )
      #
      # @example Create with default data
      #   client.templates.create(
      #     "Newsletter",
      #     subject: "{{company}} Newsletter",
      #     html: "<p>{{content}}</p>",
      #     default_data: { company: "Acme Inc" }
      #   )
      def create(name, **options)
        body = { name: name }

        body[:subject] = options[:subject] if options[:subject]
        body[:html] = options[:html] if options[:html]
        body[:text] = options[:text] if options[:text]
        body[:description] = options[:description] if options[:description]
        body[:default_data] = options[:default_data] if options[:default_data]
        body[:status] = options[:status] if options[:status]

        @client.post("/v1/templates", body)
      end

      # Update a template
      #
      # @param id [String] Template ID
      # @param options [Hash] Fields to update
      # @option options [String] :name Template name
      # @option options [String] :subject Email subject
      # @option options [String] :html HTML body content
      # @option options [String] :text Plain text body content
      # @option options [String] :description Template description
      # @option options [Hash] :default_data Default template variables
      # @option options [String] :status Template status
      # @return [Hash] Updated template
      #
      # @example Update template content
      #   client.templates.update("tmpl_xxx", html: "<h1>New content</h1>")
      def update(id, **options)
        body = {}

        body[:name] = options[:name] if options[:name]
        body[:subject] = options[:subject] if options[:subject]
        body[:html] = options[:html] if options[:html]
        body[:text] = options[:text] if options[:text]
        body[:description] = options[:description] if options[:description]
        body[:default_data] = options[:default_data] if options[:default_data]
        body[:status] = options[:status] if options[:status]

        @client.patch("/v1/templates/#{id}", body)
      end

      # Delete a template
      #
      # @param id [String] Template ID
      # @return [Hash] Deletion confirmation
      #
      # @example Delete template
      #   client.templates.delete("tmpl_xxx")
      def delete(id)
        @client.delete("/v1/templates/#{id}")
      end

      # Render a template with data (preview)
      #
      # @param id [String] Template ID
      # @param data [Hash] Template variables
      # @return [Hash] Rendered HTML and text content
      #
      # @example Preview template
      #   client.templates.render("tmpl_xxx", { name: "John", company: "Acme" })
      def render(id, data = {})
        @client.post("/v1/templates/#{id}/render", { data: data })
      end

      # Duplicate a template
      #
      # @param id [String] Template ID to duplicate
      # @param name [String] Name for the new template
      # @return [Hash] Duplicated template
      #
      # @example Duplicate template
      #   client.templates.duplicate("tmpl_xxx", "Welcome Email v2")
      def duplicate(id, name)
        @client.post("/v1/templates/#{id}/duplicate", { name: name })
      end
    end
  end
end
