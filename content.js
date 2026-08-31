
function scrapeJobDetails() {
  const pageTitle = document.title || "";
  let company = "";
  let role = pageTitle;

  
  if (pageTitle.includes(" | ")) {
    const parts = pageTitle.split(" | ");
    role = parts[0].trim();
    company = parts[1].trim();
  } 
 
  else if (pageTitle.includes(" at ")) {
    const parts = pageTitle.split(" at ");
    role = parts[0].trim();
    company = parts[1].trim();
  } 
 
  else if (pageTitle.includes("-")) {
    const parts = pageTitle.split("-");
    role = parts[0].trim();
    company = parts[1].trim();
  }

  return {
    company: company,
    role: role,
    url: window.location.href
  };
}

scrapeJobDetails();