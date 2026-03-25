+++
date = '2025-12-25T22:27:03Z'
draft = false
title = 'Blog Template'
+++

# Blog Template

## Overview

This is a template that's to be used for future blog posts. The purpose of this document is to illustrate the overall
recommended structure of the posts, with the goal of having a consistent and logical structure over time. This template
will also go over the **folder structure** for storing the blog posts.

Each post should follow these formatting conventions:

- The post title must be a **Header 1 (`#`)**
- All main sections must be **Header 2 (`##`)**
- Subsections should use **Header 3 (`###`)** and below as needed

The **Overview** section should briefly cover:

- The problem being addressed.
- Why and how the problem arises.
- Relevant use cases and scenarios.
- A brief hint at the solution(s) that will be explored.

To keep content organized, it's recommended to divide the problem into a few main parts, with each of these main parts
further dividied into subparts. That way, the post structure would resemble:

- Main part
    - Sub part 1
    - Sub part 2
    - etc.
- Main part 2
    - Sub part
- Main part 3
- Conclusion
- References

The remaining of this document will demonstrate the overall structure of the entire post, the various sections that can
be used.



> A very nice structure can be followed as in the [SpringIO](https://spring.io/guides/gs/spring-boot) posts. Their
> structure could be used as a reference for better writing technical posts.

## Section 1 - Setup

This section will start diving into the technical details, illustrating the setup at hand. For example, if the topic is
**ALB Authentication**, then this section is to, at the very least, to explain what is the current setup, which includes
but is not limited to:

- The various components involved, e.g. VM hosting application(s), internal services etc.
- Network structure e.g. a public/internal networks etc.
- Storage volume/s.
- S3 bucket/s.
- Any other relevant resources.

It is recommended to have the setup fairly compact and simple, as the setup is not the main goal of the post. The aim of
setup is to establish a baseline that readers can easily reproduce and follow along.

In case the initial setup is fairly complex and would require a decent amount of effort, then providing a repo with the
initial configuration would be preferred. In that manner, the reader would simply:

- Clone the starter repo.
- Adjust the credentials (ideally limited to a few vaiables).
- Run a few commands and the initial setup would be available.

## Section 2 - Main Topic 1

Each section following the setup will deal with one of the main topics, providing a breif description of the problem
before it's then followed by a detailed breakdown and explanation for solving it.

Code snippets can and should be provided as needed:

```json
{
  "But": "Keep them short and succint",
  "Without": "Taking too much space",
  "Otherwise": "It's easy to get lost in the code and lose track of what's happening"
}    
```

After each code snippet, provide a brief explanation and highlight any critical or crucial part of the code.

### Subtopic

In case of lengthy sections/topics, it's recommended to breakdown the issue at hand into more mangeable subproblems (or
subtopics), building and composing the solution one step at at a time.

Planning the topic beforehand and having the outline would simplify writing the post and ease the actual technical
implementation as well.

## Section 3 - Main Topic 2

Simply proceed with the other sub-topics, following the same approach as earlier while showing the link between the
various sections, illustrating how it all fits together.



> Notes can be useful, but avoid overusing them. Keep notes concise and to the point.

## Blog Folder Structure

A simple structure is recommended to be followed for storing the files, be it on S3, shared dropbox folder etc.

One approach would be to have the following tree-like structure as such:

```
.
├── blog-template.md
├── 2026
│   ├── Jan
│   │   ├── ALB-Authentication.md
│   │   ├── SLURM-deployment.md
│   │   └── fio-IO-benchmark.md
│   └── Feb
│       └── Identity-Providers-and-Federation.md
└── 2027
    └── Jan
        ├── Cross-Regional-S3-Backup.md
        └── Openstack-deployment.md
```

> Any structure can be used, as long as it's consistent and keeps things organized. The simpler and more straightforward
> it is the better.



## Conclusion

This section is optional and can be ignored, especially if the post is not lengthy enough to require a summary. However,
it is recommended for more thorough and detailed posts, as it helps to bring everything together.

A typical conclusion would include:

- A brief restatement of the original problem
- A summary of how the problem was broken down
- A short explanation of how the individual pieces fit together

An example workflow of the summary would be:

- Introduced the initial setup
- Broke the problem into smaller components:
    - Item 1
    - Item 2
- Solved Item 1 using Approach A
- Built on that solution using Approach B
- Finalized everything by running the required scripts or commands

End with a concise closing statement that reinforces the value of the solution

## References (Optional?)

This is the final section of the post and should list all resources utilized during writing of the post, including:

- Official documentation
- Blog posts and/or articles
- Repositories and sample projects

When applicable, include a link to the associated Github repository of the post

Below is an example reference list:

1. [ALB Authentication](https://docs.aws.amazon.com/elasticloadbalancing/latest/application/listener-authenticate-users.html)

2. [Identity Providers and Federation in AWS](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers.html)

3. [Sample Github Repo for AWS-Federation](https://github.com/aws-samples/aws-amplify-oidc-federation)

4. [(empty) Link to Actual Repo]()
5. [Spring IO](https://spring.io/guides/gs/spring-boot)
