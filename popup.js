const API_GATEWAY_URL = "https://zym75h52x7.execute-api.us-east-1.amazonaws.com/apply";

document.addEventListener("DOMContentLoaded", async () => {
 
  let [tab] = await chrome.tabs.query({ active: true, currentWindow: true });

 
  chrome.scripting.executeScript({
    target: { tabId: tab.id },
    files: ["content.js"]
  }, (injectionResults) => {
    if (injectionResults && injectionResults[0].result) {
      const data = injectionResults[0].result;
      
      document.getElementById("company").value = data.company;
      document.getElementById("role").value = data.role;
      document.getElementById("url").value = data.url;
    }
  });

  document.getElementById("submitBtn").addEventListener("click", async () => {
    const payload = {
      company: document.getElementById("company").value,
      role: document.getElementById("role").value,
      url: document.getElementById("url").value,
      timestamp: new Date().toISOString()
    };

    const statusDiv = document.getElementById("status");
    statusDiv.innerText = "Sending to AWS...";
    statusDiv.style.color = "blue";

    try {
      const response = await fetch(API_GATEWAY_URL, {
        method: "POST",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify(payload)
      });

      if (response.ok) {
        statusDiv.innerText = "Success! Saved to DynamoDB.";
        statusDiv.style.color = "green";
      } else {
        statusDiv.innerText = `Error: ${response.status}`;
        statusDiv.style.color = "red";
      }
    } catch (error) {
      statusDiv.innerText = "Network Error. Is API Gateway configured?";
      statusDiv.style.color = "red";
    }
  });
});