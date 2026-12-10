/*
 * Fruit Shell — XFCE panel theme toggle.
 *
 * Left click:  toggle EasySur light/dark (theme, icons, panel, Plank).
 * Right click: menu for the opt-in dark wallpaper.
 *
 * The heavy lifting lives in scripts/theme-ctl.sh so the panel plugin only
 * needs to know where that helper is.
 */
#include <libxfce4panel/libxfce4panel.h>
#include <gtk/gtk.h>
#include <glib.h>
#include <string.h>

typedef struct {
    XfcePanelPlugin *plugin;
    GtkWidget       *event_box;
    GtkWidget       *image;
    GtkWidget       *dark_wallpaper_item;
    GtkWidget       *menu;
    gboolean         updating;
} FruitThemeToggle;

static gboolean refresh_state (gpointer data);

static gchar *
helper_path (void)
{
    gchar *cfg = g_build_filename (g_get_user_config_dir (), "fruit-shell", "theme-ctl.path", NULL);
    gchar *path = NULL;

    if (g_file_get_contents (cfg, &path, NULL, NULL)) {
        g_strstrip (path);
        if (*path != '\0' && g_file_test (path, G_FILE_TEST_IS_EXECUTABLE)) {
            g_free (cfg);
            return path;
        }
        g_free (path);
    }
    g_free (cfg);
    return g_build_filename (g_get_home_dir (), ".local/bin", "fruit-theme-ctl", NULL);
}

static void
run_helper (FruitThemeToggle *self, const gchar *command, const gchar *arg)
{
    gchar *path = helper_path ();
    GError *error = NULL;

    if (!g_file_test (path, G_FILE_TEST_IS_EXECUTABLE)) {
        GtkWidget *dialog = gtk_message_dialog_new (NULL, GTK_DIALOG_MODAL,
                                                    GTK_MESSAGE_ERROR, GTK_BUTTONS_CLOSE,
                                                    "找不到主题切换脚本：%s", path);
        gtk_dialog_run (GTK_DIALOG (dialog));
        gtk_widget_destroy (dialog);
        g_free (path);
        return;
    }

    /* Detach from the panel/wrapper process group: the theme apply restarts the
       panel, which would otherwise kill this helper before it sets the wallpaper. */
    if (arg != NULL) {
        gchar *argv[] = { "/usr/bin/setsid", path, (gchar *) command, (gchar *) arg, NULL };
        g_spawn_async (NULL, argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL, &error);
    } else {
        gchar *argv[] = { "/usr/bin/setsid", path, (gchar *) command, NULL };
        g_spawn_async (NULL, argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL, &error);
    }
    g_free (path);

    if (error != NULL) {
        GtkWidget *dialog = gtk_message_dialog_new (NULL, GTK_DIALOG_MODAL,
                                                    GTK_MESSAGE_ERROR, GTK_BUTTONS_CLOSE,
                                                    "无法执行主题切换：%s", error->message);
        gtk_dialog_run (GTK_DIALOG (dialog));
        gtk_widget_destroy (dialog);
        g_error_free (error);
    } else {
        g_timeout_add (700, refresh_state, self);
    }
}

static gboolean
theme_is_dark (void)
{
    gchar *out = NULL;
    gint status = 0;
    gboolean dark = FALSE;

    if (g_spawn_command_line_sync ("xfconf-query -c xsettings -p /Net/ThemeName",
                                   &out, NULL, &status, NULL)) {
        dark = (out != NULL && strstr (out, "Dark") != NULL);
        g_free (out);
    }
    return dark;
}

static gboolean
dark_wallpaper_enabled (void)
{
    gchar *cfg = g_build_filename (g_get_user_config_dir (), "fruit-shell", "dark-wallpaper.conf", NULL);
    gchar *data = NULL;
    gboolean enabled = FALSE;

    if (g_file_get_contents (cfg, &data, NULL, NULL)) {
        enabled = (strstr (data, "ENABLED=1") != NULL);
        g_free (data);
    }
    g_free (cfg);
    return enabled;
}

static void
on_menu_show (GtkWidget *widget, gpointer data)
{
    refresh_state (data);
}

static void
on_dark_item_show (GtkWidget *widget, gpointer data)
{
    FruitThemeToggle *self = data;
    gboolean enabled = dark_wallpaper_enabled ();

    if (self->dark_wallpaper_item != NULL) {
        self->updating = TRUE;
        gtk_check_menu_item_set_active (GTK_CHECK_MENU_ITEM (self->dark_wallpaper_item), enabled);
        self->updating = FALSE;
    }
}

static gboolean
refresh_state (gpointer data)
{
    FruitThemeToggle *self = data;
    gboolean dark = theme_is_dark ();
    gboolean dark_wallpaper = dark_wallpaper_enabled ();
    const gchar *icon = dark ? "weather-clear" : "weather-clear-night";
    gchar *tooltip;

    if (!gtk_icon_theme_has_icon (gtk_icon_theme_get_default (), icon))
        icon = "preferences-desktop-theme";

    gtk_image_set_from_icon_name (GTK_IMAGE (self->image), icon, GTK_ICON_SIZE_BUTTON);
    gtk_image_set_pixel_size (GTK_IMAGE (self->image), 16);

    tooltip = g_strdup_printf ("主题：%s\n深色壁纸：%s\n左键切换浅色/深色，右键设置深色壁纸",
                               dark ? "深色" : "浅色",
                               dark_wallpaper ? "已启用" : "未启用");
    gtk_widget_set_tooltip_text (self->event_box, tooltip);
    g_free (tooltip);

    if (self->dark_wallpaper_item != NULL) {
        self->updating = TRUE;
        gtk_check_menu_item_set_active (GTK_CHECK_MENU_ITEM (self->dark_wallpaper_item), dark_wallpaper);
        self->updating = FALSE;
    }

    return G_SOURCE_REMOVE;
}

static void
on_dark_wallpaper_toggled (GtkCheckMenuItem *item, gpointer data)
{
    FruitThemeToggle *self = data;
    gboolean active;
    if (self->updating)
        return;
    active = gtk_check_menu_item_get_active (item);
    run_helper (self, "dark-wallpaper", active ? "on" : "off");
}

static void
on_choose_wallpaper (GtkMenuItem *item, gpointer data)
{
    FruitThemeToggle *self = data;
    gchar *cmd, *stdout_text = NULL;
    gint status = 0;
    GError *error = NULL;

    /* Plank is a full-width always-on-top window; hide it so the file
       chooser's bottom buttons are not covered by the dock. */
    g_spawn_command_line_sync ("pkill -x plank", NULL, NULL, NULL, NULL);
    g_usleep (300000);

    gchar *start_dir = g_build_filename (g_get_home_dir (), "Pictures", NULL);
    cmd = g_strdup_printf ("zenity --file-selection --modal --width=900 --height=600 --title=%s --filename=%s --file-filter=%s",
                           g_shell_quote ("选择深色壁纸"),
                           g_shell_quote (start_dir),
                           g_shell_quote ("图片 | *.jpg *.jpeg *.png *.webp"));
    g_free (start_dir);
    if (!g_spawn_command_line_sync (cmd, &stdout_text, NULL, &status, &error)) {
        GtkWidget *dialog = gtk_message_dialog_new (NULL, GTK_DIALOG_MODAL,
                                                    GTK_MESSAGE_ERROR, GTK_BUTTONS_CLOSE,
                                                    "无法打开文件选择器：%s", error->message);
        gtk_dialog_run (GTK_DIALOG (dialog));
        gtk_widget_destroy (dialog);
        g_error_free (error);
    } else if (g_spawn_check_wait_status (status, NULL) && stdout_text != NULL) {
        g_strstrip (stdout_text);
        if (*stdout_text != '\0')
            run_helper (self, "set-wallpaper", stdout_text);
    }
    g_free (stdout_text);
    g_free (cmd);
    g_spawn_command_line_async ("plank", NULL);
}

static void
on_open_appearance (GtkMenuItem *item, gpointer data)
{
    g_spawn_command_line_async ("xfce4-appearance-settings", NULL);
}

static gboolean
on_button_press (GtkWidget *widget, GdkEventButton *event, gpointer data)
{
    FruitThemeToggle *self = data;

    if (event->button == 3) {
        refresh_state (self);
        gtk_widget_show_all (self->menu);
        gtk_menu_popup_at_pointer (GTK_MENU (self->menu), (GdkEvent *) event);
        return TRUE;
    }
    if (event->button == 1) {
        run_helper (self, "toggle", NULL);
        return TRUE;
    }
    return FALSE;
}

static GtkWidget *
build_menu (FruitThemeToggle *self)
{
    GtkWidget *menu = gtk_menu_new ();

    self->dark_wallpaper_item = gtk_check_menu_item_new_with_label ("启用深色壁纸");
    g_signal_connect (self->dark_wallpaper_item, "toggled",
                      G_CALLBACK (on_dark_wallpaper_toggled), self);
    g_signal_connect (self->dark_wallpaper_item, "show", G_CALLBACK (on_dark_item_show), self);
    gtk_menu_shell_append (GTK_MENU_SHELL (menu), self->dark_wallpaper_item);

    GtkWidget *choose = gtk_menu_item_new_with_label ("选择深色壁纸…");
    g_signal_connect (choose, "activate", G_CALLBACK (on_choose_wallpaper), self);
    gtk_menu_shell_append (GTK_MENU_SHELL (menu), choose);

    gtk_menu_shell_append (GTK_MENU_SHELL (menu), gtk_separator_menu_item_new ());

    GtkWidget *appearance = gtk_menu_item_new_with_label ("打开外观设置…");
    g_signal_connect (appearance, "activate", G_CALLBACK (on_open_appearance), self);
    gtk_menu_shell_append (GTK_MENU_SHELL (menu), appearance);

    gtk_widget_show_all (menu);
    return menu;
}

static void
on_free_data (XfcePanelPlugin *plugin, gpointer data)
{
    FruitThemeToggle *self = data;
    if (self->menu != NULL)
        gtk_widget_destroy (self->menu);
    g_free (self);
}

static void
fruit_theme_toggle_construct (XfcePanelPlugin *plugin)
{
    FruitThemeToggle *self = g_new0 (FruitThemeToggle, 1);

    self->plugin = plugin;
    self->event_box = gtk_event_box_new ();
    gtk_event_box_set_visible_window (GTK_EVENT_BOX (self->event_box), FALSE);
    gtk_widget_add_events (self->event_box, GDK_BUTTON_PRESS_MASK);
    gtk_widget_set_size_request (self->event_box, 24, 24);

    self->image = gtk_image_new_from_icon_name ("weather-clear-night", GTK_ICON_SIZE_BUTTON);
    gtk_image_set_pixel_size (GTK_IMAGE (self->image), 16);
    gtk_container_add (GTK_CONTAINER (self->event_box), self->image);
    gtk_widget_set_tooltip_text (self->event_box, "左键切换浅色/深色；右键设置深色壁纸");

    g_signal_connect (self->event_box, "button-press-event", G_CALLBACK (on_button_press), self);
    gtk_container_add (GTK_CONTAINER (plugin), self->event_box);
    gtk_widget_show_all (GTK_WIDGET (plugin));


    xfce_panel_plugin_block_menu (plugin);
    self->menu = build_menu (self);
    g_signal_connect (self->menu, "show", G_CALLBACK (on_menu_show), self);
    g_signal_connect (plugin, "free-data", G_CALLBACK (on_free_data), self);
    refresh_state (self);
}

XFCE_PANEL_PLUGIN_REGISTER (fruit_theme_toggle_construct)
