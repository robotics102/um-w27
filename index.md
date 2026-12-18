---
title: Home
layout: home
nav_order: 1
---
# Introduction to AI and Programming
{: .no_toc }
ROB 102, Winter 2027 at the University of Michigan
{: .fs-6 .fw-300 }

This is the course page for the Winter 2027 offering of [Hello, Robot! Introduction to AI and Programming](https://hellorob.org){:target="_blank"} at the University of Michigan. This site contains information relevant to Michigan students.

{: .warning }
This page is still being revised for the Winter 2027 semester. Some information may be out of date or change before the semester begins.

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

# Meeting Times

<i class="fa-solid fa-chalkboard-user"></i> **Lectures:** 

- Mon 9:00 AM - 10:30 AM, 1060 FRB
- Wed 9:00 AM - 10:30 AM, 1060 FRB

<i class="fa-solid fa-flask"></i> **Labs:**

- Tue 9:30 AM - 11:30 AM, 4150 FRB

# Instructors

<div class="staff-row">
{% assign instructors = site.staff | where: 'role', 'Instructor' %}
{% for staffer in instructors %}
{{ staffer }}
{% endfor %}
</div>

<!-- # Graduate Instructor

<div class="staff-row">
{% assign gsis = site.staff | where: 'role', 'Graduate Student Instructor' %}
{% for staffer in gsis %}
{{ staffer }}
{% endfor %}
</div> -->

{% assign teaching_assistants = site.staff | where: 'role', 'Instructional Aide' %}
{% assign num_teaching_assistants = teaching_assistants | size %}
{% if num_teaching_assistants != 0 %}

# Instructional Aides

TBA

<!-- <div class="staff-row">
{% for staffer in teaching_assistants %}
{{ staffer }}
{% endfor %}
</div>
{% endif %} -->

# Office Hours

Office hours will be held in **FRB 2000** and on **Zoom**.

The schedule can be found below.

TBA

<!-- <iframe src="https://calendar.google.com/calendar/embed?src=c_b1d64f89dcdf1427368e56b482f721e530a1971d8867baae6d9b0b11bf734d5b%40group.calendar.google.com&ctz=America%2FNew_York" style="border: 0" width="800" height="600" frameborder="0" scrolling="no"></iframe> -->
