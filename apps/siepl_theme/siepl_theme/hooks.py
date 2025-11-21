app_name = "siepl_theme"
app_title = "SIEPL ERP"
app_publisher = "SIEPL"
app_description = "ERP Application streamlines and integrates core business processes—such as finance, HR, manufacturing, and supply chain management—into a single, unified system with a centralized database. It provides a single source of truth across the organization, enabling enhanced efficiency, real-time insights, and better decision-making."
app_email = "sieplinc@gmail.com"
app_license = "mit"

# Apps
# ------------------

# required_apps = []

# Each item in the list will be shown as an app in the apps page
# add_to_apps_screen = [
# 	{
# 		"name": "siepl_theme",
# 		"logo": "/assets/siepl_theme/logo.png",
# 		"title": "SIEPL ERP",
# 		"route": "/siepl_theme",
# 		"has_permission": "siepl_theme.api.permission.has_app_permission"
# 	}
# ]

# Includes in <head>
# ------------------

# include js, css files in header of desk.html
app_include_css = "/assets/siepl_theme/css/siepl_theme.css"
# app_include_js = "/assets/siepl_theme/js/siepl_theme.js"

# include js, css files in header of web template
# web_include_css = "/assets/siepl_theme/css/siepl_theme.css"
# web_include_js = "/assets/siepl_theme/js/siepl_theme.js"

# include custom scss in every website theme (without file extension ".scss")
# website_theme_scss = "siepl_theme/public/scss/website"

# include js, css files in header of web form
# webform_include_js = {"doctype": "public/js/doctype.js"}
# webform_include_css = {"doctype": "public/css/doctype.css"}

# include js in page
# page_js = {"page" : "public/js/file.js"}

# include js in doctype views
# doctype_js = {"doctype" : "public/js/doctype.js"}
# doctype_list_js = {"doctype" : "public/js/doctype_list.js"}
# doctype_tree_js = {"doctype" : "public/js/doctype_tree.js"}
# doctype_calendar_js = {"doctype" : "public/js/doctype_calendar.js"}

# Svg Icons
# ------------------
# include app icons in desk
# app_include_icons = "siepl_theme/public/icons.svg"

# Home Pages
# ----------

# application home page (will override Website Settings)
# home_page = "login"

# website user home page (by Role)
# role_home_page = {
# 	"Role": "home_page"
# }

# Generators
# ----------

# automatically create page for each record of this doctype
# website_generators = ["Web Page"]

# Jinja
# ----------

# add methods and filters to jinja environment
# jinja = {
# 	"methods": "siepl_theme.utils.jinja_methods",
# 	"filters": "siepl_theme.utils.jinja_filters"
# }

# Installation
# ------------

# before_install = "siepl_theme.install.before_install"
# after_install = "siepl_theme.install.after_install"

# Uninstallation
# ------------

# before_uninstall = "siepl_theme.uninstall.before_uninstall"
# after_uninstall = "siepl_theme.uninstall.after_uninstall"

# Integration Setup
# ------------------
# To set up dependencies/integrations with other apps
# Name of the app being installed is passed as an argument

# before_app_install = "siepl_theme.utils.before_app_install"
# after_app_install = "siepl_theme.utils.after_app_install"

# Integration Cleanup
# -------------------
# To clean up dependencies/integrations with other apps
# Name of the app being uninstalled is passed as an argument

# before_app_uninstall = "siepl_theme.utils.before_app_uninstall"
# after_app_uninstall = "siepl_theme.utils.after_app_uninstall"

# Desk Notifications
# ------------------
# See frappe.core.notifications.get_notification_config

# notification_config = "siepl_theme.notifications.get_notification_config"

# Permissions
# -----------
# Permissions evaluated in scripted ways

# permission_query_conditions = {
# 	"Event": "frappe.desk.doctype.event.event.get_permission_query_conditions",
# }
#
# has_permission = {
# 	"Event": "frappe.desk.doctype.event.event.has_permission",
# }

# DocType Class
# ---------------
# Override standard doctype classes

# override_doctype_class = {
# 	"ToDo": "custom_app.overrides.CustomToDo"
# }

# Document Events
# ---------------
# Hook on document methods and events

# doc_events = {
# 	"*": {
# 		"on_update": "method",
# 		"on_cancel": "method",
# 		"on_trash": "method"
# 	}
# }

# Scheduled Tasks
# ---------------

# scheduler_events = {
# 	"all": [
# 		"siepl_theme.tasks.all"
# 	],
# 	"daily": [
# 		"siepl_theme.tasks.daily"
# 	],
# 	"hourly": [
# 		"siepl_theme.tasks.hourly"
# 	],
# 	"weekly": [
# 		"siepl_theme.tasks.weekly"
# 	],
# 	"monthly": [
# 		"siepl_theme.tasks.monthly"
# 	],
# }

# Testing
# -------

# before_tests = "siepl_theme.install.before_tests"

# Overriding Methods
# ------------------------------
#
# override_whitelisted_methods = {
# 	"frappe.desk.doctype.event.event.get_events": "siepl_theme.event.get_events"
# }
#
# each overriding function accepts a `data` argument;
# generated from the base implementation of the doctype dashboard,
# along with any modifications made in other Frappe apps
# override_doctype_dashboards = {
# 	"Task": "siepl_theme.task.get_dashboard_data"
# }

# exempt linked doctypes from being automatically cancelled
#
# auto_cancel_exempted_doctypes = ["Auto Repeat"]

# Ignore links to specified DocTypes when deleting documents
# -----------------------------------------------------------

# ignore_links_on_delete = ["Communication", "ToDo"]

# Request Events
# ----------------
# before_request = ["siepl_theme.utils.before_request"]
# after_request = ["siepl_theme.utils.after_request"]

# Job Events
# ----------
# before_job = ["siepl_theme.utils.before_job"]
# after_job = ["siepl_theme.utils.after_job"]

# User Data Protection
# --------------------

# user_data_fields = [
# 	{
# 		"doctype": "{doctype_1}",
# 		"filter_by": "{filter_by}",
# 		"redact_fields": ["{field_1}", "{field_2}"],
# 		"partial": 1,
# 	},
# 	{
# 		"doctype": "{doctype_2}",
# 		"filter_by": "{filter_by}",
# 		"partial": 1,
# 	},
# 	{
# 		"doctype": "{doctype_3}",
# 		"strict": False,
# 	},
# 	{
# 		"doctype": "{doctype_4}"
# 	}
# ]

# Authentication and authorization
# --------------------------------

# auth_hooks = [
# 	"siepl_theme.auth.validate"
# ]

# Automatically update python controller files with type annotations for this app.
# export_python_type_annotations = True

# default_log_clearing_doctypes = {
# 	"Logging DocType Name": 30  # days to retain logs
# }

