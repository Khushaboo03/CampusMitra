using System;
using UnityEngine;

/// Attach this script to a GameObject named exactly "FlutterBridge".
/// Flutter posts:
///   ReceivePathRequest("START:<Start_Node_ID>;DEST:<Dest_Node_ID>")
///   ReceiveCameraCommand("RESET_CAMERA" | "TOGGLE_FLOOR" | "RECENTER_AVATAR")
/// This script sends:
///   NAVIGATION_STARTED
///   DESTINATION_REACHED
public class FlutterBridge : MonoBehaviour
{
    public void ReceivePathRequest(string payload)
    {
        Debug.Log("Flutter path payload: " + payload);
        SendToFlutter("NAVIGATION_STARTED");
        // Hook your A* / NavMesh pathfinding here using START and DEST node names.
    }

    public void ReceiveCameraCommand(string command)
    {
        Debug.Log("Flutter camera command: " + command);
    }

    public void NotifyDestinationReached()
    {
        SendToFlutter("DESTINATION_REACHED");
    }

    private void SendToFlutter(string message)
    {
#if UNITY_ANDROID && !UNITY_EDITOR
        try
        {
            UnityMessageManager.Instance.SendMessageToFlutter(message);
        }
        catch (Exception ex)
        {
            Debug.LogWarning("Unable to send Unity message to Flutter: " + ex.Message);
        }
#endif
    }
}
