+++
date = '2025-12-25T22:26:24Z'
draft = false
title = 'Hugo Overview'
mermaid = true
+++

# Hugo Overview

## Overview

The aim of this document is to provide a clear and practical overview of setting up a Hugo site with an appropriate
theme. The following topics will be covered:

- Setup and installation
- Site creation
- Site folder structure
- Content structure
- Local Deployment

## Setup and Installation

The following tools have other be installed before performing any hugo-related tasks:

- **Hugo**
- **Git**

On Alpine, both of the packages can be installed via the `apk` package manager:

```bash
doas apk add --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/community hugo
doas apk add git
```

Once installed, `hugo` can be used to generate and manage static sites.

## Site Creation

The site can be created after the prerequisite tools have been installed. An overview of the workflow and steps needed
is given below:

- Create a new site using `hugo new site <name-of-site`
- Initialize the new site as a git repo using `git init`
- Add a theme for the site by using `git submodule add`
- Edit the `hugo.toml` config file to set the desired theme
- Start the site using the `hugo server` command

These steps would be then translated into the following corresponding commands:

```bash
hugo new site quickstart
cd quickstart
git init
git submodule add https://github.com/theNewDynamic/gohugo-theme-ananke.git themes/ananke
echo "theme = 'ananke'" >> hugo.toml
hugo server
```

> `hugo` does not ship with a default theme (check the
> corresponding  [github issue](https://github.com/gohugoio/hugo/issues/2864)). If a theme is not configured then the
> site
> will appear broken, displaying a  `Page not found`.

### Create a Post

The following command can be used to create a new post:

```bash
hugo new content content/posts/blog-template.md
```

The command above will create a new Markdown file with the name `blog-template` in the `content/posts` directory.

> The folder structure will be explained in more detail in a later next section.

The generated file will be prepopulated with **front matter**, in TOML format, as such:

```toml
+++
date = '2025-12-25T18:59:30Z'
draft = true
title = 'Blog Template'
+++
```

> Hugo generates this file based on a predfined archetype, lcoated at `archetypes/default.md`

By default, the `draft` is set to true, so `hugo` will **not** publish this page. Once the editing is done, the variable
`draft = true` has to be updated and set to `draft = false` , so that `hugo` would dispaly the actual post. The command
below is used to build and deploy the changes:

```bash
hugo
```

## Site Folder Structure

When a new site is created, Hugo generates a default site-skeleton with mostly empty directories:

```shell
.
├── archetypes
│   └── default.md
├── assets
├── content
├── data
├── hugo.toml
├── i18n
├── layouts
├── static
└── themes
```

Below is a brief description of the most important and relevant directories:

- [archetypes](https://gohugo.io/content-management/data-sources/): Defines templates for new content types (posts,
  articles, tutorials etc.)

- [assets](https://gohugo.io/hugo-pipes/introduction/): Contains global resources, which are processed by **hugo pipes
  **, such as images, CSS, JS etc.

- [content](https://gohugo.io/content-management/organization/): Holds all the markdown files and site content. This
  directory defines the structure of the site.

- [i18n](https://gohugo.io/content-management/multilingual/): Contains translation files for multilingual site support.

- [layouts](https://gohugo.io/templates/): Custom templates for pages, menus, error page and other are storaed in this
  directory.

- **static**: Static content, such as a favicon, **robots.txt** or others can be added into this directory.

- [themes](https://gohugo.io/quick-reference/glossary/#theme): Contains the installde themes. Multiple themes can be
  installed, though only one can be actively set and used.

  > Each theme has its own skeleton structure as well, resembling the actual site structure.

- [hugo.toml](https://gohugo.io/configuration/introduction/): This is the main configuration file for the site. Common
  settings include, but are not limited to:

    - Theme
    - Build output
    - Cache
    - Security

## Content Structure

Initially, most work will be done in the `content` directory, with the `themes` acting as the presentation layer. A
recommended starting structure is displyed below as such:

```shell
content/
└── posts
    ├── 2025
    │   ├── blog-template
    │   │   ├── image.png
    │   │   └── index.md
    │   └── blog-template-2
    │       ├── image.png
    │       └── index.md
    └── 2026
        └── hugo-overview.md

```

Hugo supports leaf content (not belonging to a dedicated folder), however, using one folder per post is recommended for
consistency and grouping any relevant assets (images, code snippets etc.)

> Different themes might lend themselves to a different folder structure and/or naming-convention. However, content
> organization is flexible and can be adapted as needed.

## Local Deployment

The deployment will run inside of a Docker (or Podman) container, so that no dependencies are installed on the host
machine. Based on the initial instructions from the [Setup and Installation](#setup-and-installation) section, the
following `Dockerfile` can be used:

```dockerfile
FROM alpine:3.23.2

RUN apk add --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/community hugo &&  \
    apk add --no-cache git && \
    apk add --no-cache nano && \
    rm -rf /var/cache/apk/*

ENTRYPOINT ["sh"]
```

> The `--no-cache` is used to minimize the size of the image by preventing package cache retention.

Then simply build the image using the following command:

### Building the Image

Given the `Dockerfile`, the image can then be built using the following command:

```shell
podman build . -t gohugo
```

Simply verify the image's present and display the relevant info regarding it:

```shell
podman images
# output:
REPOSITORY                TAG         IMAGE ID      CREATED       SIZE
localhost/gohugo          latest      3d5d24b7f7f7  4 hours ago   122 MB
```

### Run the Container

By default, `hugo` listens on the port `1313` when running the server. For that, the container is started by using the
command:

```shell
podman run -p 1313:1313 -it -d --name gohugo gohugo
```

Afterwards, accessing the container shell can be done by:

```shell
podman exec -it gohugo sh
```

All site configuration, theme setup, content editing and other hugo-related tasks can be performed inside of the
container.

## Recommended Themes

The following themes have been tested and are currently considered in the finalists list:

- [Hugo Clarity](https://github.com/chipzoller/hugo-clarity): Based on VMWare, fairly nice and simple interface, solid
  choice.
- [Hugo Mixedpaper](https://github.com/wayjam/hugo-theme-mixedpaper): Nice and simple interface but has low adoption on
  github (18 stars)
- [Hugo Next](https://github.com/hugo-next/hugo-theme-next/tree/main): A bit too fancy with the animations, dark theme
  and requires some time to properly configure/customize the theme
- [Hugo Stack](https://github.com/CaiJimmy/hugo-theme-stack): Very nice, clean and modern interface. A bit complicated
  if customization is needed. Recommended approach is to take
  the [starter proejct](https://github.com/CaiJimmy/hugo-theme-stack-starter) as a template and then go from there.
- [Hextra](https://github.com/imfing/hextra): Very snappy and clean interface. Downside is that `go` must be installed
  for this to work, aside from that it looks very promising. Similar to the **hugo-stack**, take
  the [starter project](https://github.com/imfing/hextra-starter-template?tab=readme-ov-file) as a template and then go
  from there.

### Testing Themes

Themes can be tested by mounting local directories into the running container:

```shell
podman run -p 1313:1313 -v ./templates:/hugo-templates -it -d --name gohugo gohugo
podman exec -it gohugo sh
#inside of the container
cd hugo-templates/
```

The `hugo-templates` directory will contain five different `hugo` sites, each site representingthe corresponding theme:

```shell
ls
hugo-ananke               hugo-mixedpaper           hugo-theme-stack-starter
hugo-clarity              hugo-theme-next           image.png
```

Finally, to test a theme, simply perform the following commands:

```shell
cd hugo-mixed-paper
hugo server --bind=0.0.0.0
```

The above will then serve the site with the `mixed-paper` theme being set, accessible from the browser at
`localhost:1313`.

## Mermaid Support

All of the steps covered here are thanks
to [Guillaumea's post](https://blog.guillaumea.fr/post/adding-mermaid-diagrams-to-hugo-sites/).

Four steps are required to enable Mermaid:

- Create a `mermaid.html` partial file in the `themes/<theme-name>/layouts/partials` directory.
- Include the partial in the base template, located at `themes/<theme-name>/_default/baseof.html`
- Set the parameter `mermaid = true` in the `Frontmatter` of the post.

### Creating the Partial File

Simply create the `mermaid.html` file at the `themes/<theme-name>/layouts/partials` directory and add the following
code:

```javascript
{
    {
        if .
        Params.mermaid
    }
}
<script src="https://cdn.jsdelivr.net/npm/mermaid/dist/mermaid.min.js"></script>
<script>
    document.addEventListener('DOMContentLoaded', function () {
    // Look for mermaid code blocks
    const mermaidBlocks = document.querySelectorAll('pre code.language-mermaid');
    if (mermaidBlocks.length > 0) {
    mermaid.initialize({
    startOnLoad: false,
    theme: 'default',
    flowchart: {
    useMaxWidth: true
}
});

    mermaidBlocks.forEach((block, index) => {
    const graphDefinition = block.textContent;
    const div = document.createElement('div');
    div.className = 'mermaid';
    div.innerHTML = graphDefinition;
    block.parentNode.parentNode.replaceChild(div, block.parentNode);
});

    mermaid.init();
}
});
</script>
{
    {
        end
    }
}
```

The first line is an if condition that checks if the parameter `mermaid` is set. If the expression evaluates to true,
then it renders the actual mermaid block, in which the mermaid block performs the following:

- It references the `javascript` script for rendering a mermaid block
- Initializes mermaid with the following parameters:
    - `startOnLoad: false`
    - `useMaxWidth: true`
- It loops over each mermaid block found in the post and, for each mermaid block, it:
    - Performs the rendering
    - Creates a `div` element and sets the proper `class` for the `div` so that it gets rendered properly (style, theme
      etc.)
    - Replaces the `mermaid` code block with the actual rendered diagram.

### Include the Partial in the Base Template

Once the mermaid partial file has been created, it simply needs to be referenced in the base template. The base template
can be found in `themes/<theme-name>/layouts/_default/baseof.html`. The mermaid partial is added as such:

```javascript
...
<body>
...
{{partial "mermaid.html".}}
</body>
```

### Set the Mermaid parameter in Post

The setup is done and now all that's needed is to simply set the mermaid parameter in the post. To do that, the
parameter is added to the `Front Matter` (metadata) of the post as such:

```toml
mermaid = true
```

The partial script would check this exact parameter, if it's set to true, then the Mermaid code blocks would be
rendered. However, if it's set to false, even if there are Mermaid blocks in the post, they will not get rendered
because the partial code-snippet (which performs the actual initialization and rendering of Mermaid) will not be
executed.

Below are sample Mermaid blocks to demonstrate how they get rendered:

````mermaid
graph TD
;
    A --> B;
    A --> C;
    B --> D;
    C --> D;
````

```mermaid
gantt
    dateFormat YYYY-MM-DD
    title Adding GANTT diagram to mermaid
    excludes weekdays 2014-01-10

    section A section
        Completed task: done, des1, 2014-01-06, 2014-01-08
        Active task: active, des2, 2014-01-09, 3d
        Future task: des3, after des2, 5d
        Future task2: des4, after des3, 5d

```

## Image Integration

Integrating images in Hugo can be a bit tricky, as it requires a deeper understanding of the public folder structure
generated during site deployment. Before the build step, the posts are organized as follows:

```shell
hugo-mixedpaper/content/posts/
├── 2025
│   ├── blog-template.md
│   └── hugo-overview.md
└── 2026
    └── localstack-deployment.md
```

Hugo will then generate the following structure:

```shell
hugo-mixedpaper/public/posts/2025/
├── blog-template
│ └── index.html
└── hugo-overview
    └── index.html
```

Notice that for each post, Hugo creates a new directory with the same name as the original ***.md** file, and places a
single **index.html** file inside it. This is known as a Page Bundle. A Page Bundle is simply a directory that groups
all related assets and resources for a post. In this case, each bundle contains only one file.

When adding an image, the structure has to be adjusted as such:

```shell
hugo-mixedpaper/content/posts/2025
├── blog-template.md
└── hugo-overview
    ├── aws-example.png
    └── index.md
```

A new directory is created and the Markdown file is renamed to **index.md**, with the image residing at the same level.
This ensures that all generated resources remain at the same directory level.

After building the site, the **public** folder will contain:

```shell
hugo-mixedpaper/public/posts/2025/
├── blog-template
│   └── index.html
└── hugo-overview
    ├── aws-example.png
    └── index.html
```

Now the image resides in the same directory as the generated index.html, and it will render correctly. The image can be
referenced simply as:

```shell
![drawio diagram](aws-example.png "drawIO!")
```

![drawio diagram](aws-example.png "drawIO!")

## References

1. [Hugo Installation](https://gohugo.io/installation/linux/)
2. [How to Install Git on Alpine Linux](https://www.cyberciti.biz/faq/install-git-command-on-alpine-linux/)
3. [Hugo Quickstart Guide](https://gohugo.io/getting-started/quick-start/)
4. [Hugo's Supported Metadata Fields](https://gohugo.io/content-management/front-matter/)
5. [Adding Mermaid to Hugo Sites](https://blog.guillaumea.fr/post/adding-mermaid-diagrams-to-hugo-sites/)
