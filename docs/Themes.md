# ShinyCMS: Themes

The recommended way to start building a new site on ShinyCMS is to create a theme for it (unless you intend to use one of the included themes, with no modifications and no additional templates required).

A theme is a directory of templates, stylesheets, and images that override the ShinyCMS defaults. Whenever a template isn't present in your theme, ShinyCMS falls back to the default one - so you can start small, and only override the things you want to change.

Keeping your changes in a theme also means that you can fetch updates to ShinyCMS without them overwriting your customisations.

* [Quick start](#quick-start)
* [Theme structure](#theme-structure)
* [Overriding the default templates](#overriding-the-default-templates)
* [Stylesheets, images, and JavaScript](#stylesheets-images-and-javascript)
* [Templates for pages, products, newsletters, and forms](#templates-for-pages-products-newsletters-and-forms)
* [Choosing which theme to use](#choosing-which-theme-to-use)
* [Troubleshooting](#troubleshooting)
* [Contributing a theme](#contributing-a-theme)


## Quick start

This creates a small working theme called `my_site`, with its own styles, footer, and page template. You'll need a working [local installation](INSTALL.md) first.

### 1. Create the directories

```bash
mkdir -p themes/my_site/{images,stylesheets}/my_site
mkdir -p themes/my_site/views/{includes,shiny_pages/pages}
```

Theme names must be valid directory names on whatever operating system you intend to deploy ShinyCMS on. Something in `snake_case` is a safe bet on most platforms.

### 2. Add a stylesheet

`themes/my_site/stylesheets/my_site/index.css`

```css
/*
 *= require my_site/main
 */
```

`themes/my_site/stylesheets/my_site/main.scss`

```scss
$accent: #0b6b50;

body {
  line-height: 1.6;
}

a {
  color: $accent;
}
```

### 3. Load the stylesheet

Copy the default `<head>` content into your theme:

```bash
cp plugins/ShinyCMS/app/views/shinycms/includes/_head.html.erb themes/my_site/views/includes/
```

Then add your stylesheet to the copy, after the line that loads `shinycms/main_site`:

```erb
<%= stylesheet_link_tag 'my_site' %>
```

Keep the `shinycms/main_site` line if you want to build on the default styles, or remove it to start from scratch.

### 4. Override a template

`themes/my_site/views/includes/_footer.html.erb`

```erb
<p>
  &copy; <%= Time.zone.now.year %> <%= site_name %>
</p>
```

### 5. Add a page template

`themes/my_site/views/shiny_pages/pages/standard.html.erb`

```erb
<h1><%= heading %></h1>

<%= sanitize body %>
```

### 6. Use the theme

Add this to `.env.development.local`, then restart the server:

```bash
SHINYCMS_THEME=my_site
```

### 7. Create a page

In the admin area:

1. Go to `/admin/pages/templates/new`, and add a template that uses the `standard` template file
2. Go to `/admin/pages/new`, and add a page that uses that template
3. Edit the new page, to fill in its heading and body


## Theme structure

```
themes/my_site/
├── images/my_site/
├── stylesheets/my_site/
│   ├── index.css                         # loaded as 'my_site'
│   └── main.scss
└── views/
    ├── layouts/main_site.html.erb        # overall page structure
    ├── includes/                         # head, footer, etc
    ├── menu/                             # main menu
    ├── blog/show/                        # partials from the ShinyBlog plugin
    ├── shiny_blog/blog/                  # full pages from the ShinyBlog plugin
    ├── shiny_forms/form_mailer/          # form email templates
    ├── shiny_newsletters/newsletter_mailer/  # newsletter templates
    ├── shiny_pages/pages/                # page templates
    └── shiny_shop/products/              # product templates
```

All of these are optional. Even an empty directory is a valid theme (although not a very interesting one) :)

The second `my_site` directory inside `images` and `stylesheets` is important. The assets from every theme share the same namespace, so without it your files could clash with files from another theme.


## Overriding the default templates

To override a template, copy it into the `views` directory of your theme and edit the copy. The path you need depends on where the template comes from, and how it is used:

| Type of template | Default location | Location in your theme |
|---|---|---|
| Core templates | `plugins/ShinyCMS/app/views/shinycms/includes/_footer.html.erb` | `views/includes/_footer.html.erb` |
| Full pages from a plugin | `plugins/ShinyBlog/app/views/shiny_blog/blog/index.html.erb` | `views/shiny_blog/blog/index.html.erb` |
| Plugin partials, rendered with a path | `plugins/ShinyBlog/app/views/shiny_blog/blog/show/_post_header.html.erb` | `views/blog/show/_post_header.html.erb` |
| Plugin partials, rendered without a path | `plugins/ShinyBlog/app/views/shiny_blog/blog/_sidebar.html.erb` | `views/shiny_blog/blog/_sidebar.html.erb` |

The last two are easy to mix up. To find out which one you need, look at the line that renders the partial, and use the path it gives:

* `render partial: 'blog/show/post_header'` has a path, so the file goes in `views/blog/show/`
* `render partial: 'sidebar'` has no path, so the file goes in the same directory as the page that renders it: `views/shiny_blog/blog/`
* `render partial: 'shinycms/posts/show/next_and_previous_post_links'` starts with `shinycms/`, so in this case the file does go in `views/shinycms/posts/show/`

### Useful templates to start with

These are all in `plugins/ShinyCMS/app/views/shinycms/`:

| Template | Contents |
|---|---|
| `layouts/main_site.html.erb` | The overall structure of every page on the main site |
| `includes/_head.html.erb` | Stylesheets, page title, and feed links |
| `includes/_footer.html.erb` | Log in/out links, and credits |
| `includes/_footer_javascript.html.erb` | The scripts which show and hide the comment forms |
| `includes/_messages.html.erb` | Alerts and notices |
| `menu/_menu.html.erb` | The main menu |

### If you override the layout

The blog and news pages have a sidebar. They create it by rendering a partial called `right_sidebar_join` part-way through the page, which closes one `<div>` and opens another. This means that your layout must have a `<div>` directly around `yield`:

```erb
<main class="<%= 'with-sidebar' if @sidebar_position.present? %>">
  <div class="content">
    <%= yield %>
  </div>
</main>
```

The second `<div>` has the class `sidebar`, which you can use to style it. `@sidebar_position` is only set on pages that have a sidebar.

Your layout should also keep these parts of the default layout:

* `includes/messages`, or people won't see any alerts or notices
* `admin/includes/admin_toolbar`, and the check around it, or admins will lose their toolbar
* `includes/footer_javascript`, or the comment and reply forms won't open

### Helpers

There are [helpers](Developers/helpers.md) for common tasks, such as `recent_blog_posts( 5 )` and `feature_enabled?( :tags )`.

If your theme uses anything from a plugin then check that the plugin is loaded first, so that your theme still works on sites without it:

```erb
<% if plugin_loaded?( :ShinyBlog ) && feature_enabled?( :blog ) %>
  <% recent_blog_posts( 5 ).each do |post| %>
  <%= link_to post.title, post.path %>
  <% end %>
<% end %>
```


## Stylesheets, images, and JavaScript

### Stylesheets

Put your stylesheets in `themes/my_site/stylesheets/my_site/`. The `index.css` file in there is the one that gets loaded by `stylesheet_link_tag 'my_site'`; use it to `require` your other files.

The styles are compiled with SassC, which doesn't support some newer Sass features, such as `@use`.

### Images

Put your images in `themes/my_site/images/my_site/`, and include the theme name when you refer to them.

In SCSS:

```scss
.banner {
  background: image-url('my_site/banner.jpg');
}
```

In a template:

```erb
<%= image_tag 'my_site/logo.png', alt: site_name %>
```

### JavaScript

Put your JavaScript in `public/js/my_site/`, and load it with a `<script>` tag in your own copy of `includes/_footer_javascript.html.erb`:

```html
<script src="/js/my_site/main.js"></script>
```

> The included themes have JavaScript files in `themes/javascript`, but these are not currently available to `javascript_include_tag`. Eventually the plan is that theme JavaScript will go in `themes/my_site/javascript`.


## Templates for pages, products, newsletters, and forms

These templates control the layout of content that is edited in the admin area. Most of them only exist in themes, so you will need to create at least one for each of these features that you want to use:

| Feature | Directory in `views` | Files needed |
|---|---|---|
| [Pages](Features/Plugins/ShinyPages.md) | `shiny_pages/pages/` | `name.html.erb` |
| [Shop](Features/Plugins/ShinyShop.md) products | `shiny_shop/products/` | `name.html.erb` |
| [Newsletters](Features/Plugins/ShinyNewsletters.md) | `shiny_newsletters/newsletter_mailer/` | `name.html.mjml` and `name.text.erb` |
| [Forms](Features/Plugins/ShinyForms.md) (optional) | `shiny_forms/form_mailer/` | `name.html.mjml` and `name.text.erb` |

For pages, products, and newsletters, you also need to add a Template in the admin area, which tells ShinyCMS to use the file. The list of files to choose from comes from the theme that is currently in use.

There are examples of page, product, and newsletter templates in the Halcyonic theme.

### Editable content in page and product templates

When you add a Template in the admin area, ShinyCMS looks through the file for variables, and creates an editable element for each one:

| In your template | Type of element |
|---|---|
| `<%= heading %>` | Short text |
| `<%= simple_format introduction %>` | Long text |
| `<%= sanitize body %>` | HTML |
| `<%= image_tag url_for( photo ) %>` | Image |
| `<%= banner_image %>` (any name containing `image`) | Image |

This is a simple search, not a full ERB parser, so there are some things to watch out for:

* The spaces inside the tags are required; `<%=heading%>` will not be found
* Variables in more complicated code will not be found - for example, `<%= image_tag photo if photo.attached? %>`. You can add elements for these by hand, by editing the Template in the admin area
* Helpers without any arguments look the same as variables, so `<%= site_name %>` in a page template will create an element called `site_name`. Use helpers like this in your layout or partials instead
* If you use the same variable in two different ways, you will get two elements with the same name

### Editable content in newsletter templates

Newsletter templates work in the same way, but the variables are written differently:

```erb
<%= @elements[:heading] %>
<%= simple_format @elements[:introduction] %>
```

The HTML part of a newsletter is written in [MJML](Features/MainApp/mjml.md).

### Changing a template that is already in use

The elements are created when you add the Template, and then copied to each page when you add the page. If you add a new variable to a template file after that, you will need to add a matching element to the Template, and to each page that already uses it. Until you do, those pages will show an error.


## Choosing which theme to use

ShinyCMS uses the first of these that matches an existing theme:

1. The user's own `theme_name` setting, if you have made that setting user-overridable (this is experimental, and currently untested)
2. The `theme_name` setting for the site, in the Site Settings section of the admin area
3. The `SHINYCMS_THEME` environment variable

If none of them match then the default templates are used, without any warning.

If you switch an existing site to a different theme, check your pages. Any that use a template file which isn't in the new theme will show an error, until you give them a different Template.


## Troubleshooting

| Problem | Things to check |
|---|---|
| The theme isn't being used | The name must match the directory name exactly. A theme name in Site Settings takes priority over `SHINYCMS_THEME`. |
| 'Asset not present in the asset pipeline' error | Restart the server. Theme asset directories are only added when it starts. |
| Changes to a partial have no effect | It may be in the wrong directory; see [Overriding the default templates](#overriding-the-default-templates). |
| The list of template files is empty | The current theme has no files in the matching directory, or isn't being used. |
| Part of a template isn't editable | Its variable wasn't found; see [Editable content](#editable-content-in-page-and-product-templates). |
| 'Undefined local variable or method' error on a page | The page has no element for a variable in its template; see [Changing a template that is already in use](#changing-a-template-that-is-already-in-use). |
| 'This site does not have any content yet' | The site has no top-level pages. Add one in the admin area. |


## Contributing a theme

If you'd like your theme to be included with ShinyCMS, please read the [contributing guide](Contributing.md) first. Before you submit it, check that:

* It works with the blog, news, tag, and login pages, as well as with your own page templates
* It works on small screens, and can be used with only a keyboard
* It still works if optional plugins and features are turned off
* Any templates, fonts, or images from other people have a compatible licence, and are credited in [Licensing](Licensing/index.md)
