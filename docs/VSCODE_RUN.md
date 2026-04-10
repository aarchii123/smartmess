# How to Run Smart Mess in VS Code

This guide explains how to run the project directly from VS Code.

## Prerequisites

1.  **Java Extension Pack**: Ensure you have installed the "Extension Pack for Java" by Microsoft in VS Code.
2.  **Maven**: Ensure `mvn` is installed and available in your terminal (check with `mvn -v`).
3.  **MySQL Server**: Ensure your MySQL server created earlier is running (`smartmess` database must exist).

## Option 1: Automatic Run (Recommended)

I have configured a task runner for you.

1.  Press `Ctrl+Shift+B` (or `Cmd+Shift+B` on Mac).
2.  Select **"Run Smart Mess (Jetty)"**.
3.  Wait for the terminal to show `[INFO] Started Server...`.
4.  Open your browser and go to:
    **[http://localhost:8081/smartmess/](http://localhost:8081/smartmess/)**

This uses the embedded Jetty server I just added to your `pom.xml`. No need to install Tomcat separately!

## Option 2: Using the Terminal

If you prefer using the command line:

1.  Open the terminal in VS Code (`Ctrl+` `).
2.  Run the following command:
    ```bash
    mvn jetty:run
    ```
3.  The application will start at `http://localhost:8081/smartmess/`.
4.  To stop the server, press `Ctrl+C` in the terminal.

## Option 3: Using Tomcat Extension (Advanced)

If you have valid Tomcat server installed:

1.  Install "Community Server Connectors" extension.
2.  In the "Servers" view, right-click -> Create New Server -> Tomcat 10.x.
3.  Point it to your local Tomcat installation.
4.  Right-click the server -> "Add Deployment" -> Select the `smartmess` folder.
5.  Right-click -> "Start Server".

## Troubleshooting

-   **Port 8080 already in use**:
    -   By default, this project runs Jetty on **8081** to avoid conflicts.
    -   If you still want to use 8080, stop what's using the port and change the port in `pom.xml`:
        ```xml
        <configuration>
            <httpConnector>
                <port>9090</port> <!-- Change to 9090 -->
            </httpConnector>
        </configuration>
        ```
-   **Database Access Denied**:
    -   Check `src/main/java/com/msu/smartmess/config/DatabaseConfig.java`.
    -   Verify your password is correct (`aarchi@123`).
    -   Verify the database `smartmess` exists in MySQL Workbench.
