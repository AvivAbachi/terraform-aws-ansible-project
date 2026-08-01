const API_BASE_URL = window.API_BASE_URL || "http://localhost:8080";

const form = document.querySelector("#product-form");
const titleInput = document.querySelector("#title");
const priceInput = document.querySelector("#price");
const productList = document.querySelector("#product-list");
const formMessage = document.querySelector("#form-message");
const listMessage = document.querySelector("#list-message");
const refreshButton = document.querySelector("#refresh-button");

function setMessage(element, message, isError = false) {
  element.textContent = message;
  element.classList.toggle("error", isError);
}

async function request(path, options) {
  const response = await fetch(`${API_BASE_URL}${path}`, options);
  const body = await response.json();

  if (!response.ok) {
    throw new Error(body.error || "The request could not be completed.");
  }

  return body;
}

function renderProducts(products) {
  productList.replaceChildren();

  if (products.length === 0) {
    setMessage(listMessage, "No products yet.");
    return;
  }

  setMessage(listMessage, "");
  for (const product of products) {
    const item = document.createElement("li");
    item.className = "product-item";

    const details = document.createElement("div");
    const name = document.createElement("div");
    name.className = "product-name";
    name.textContent = product.title;
    const price = document.createElement("div");
    price.className = "product-price";
    price.textContent = `$${Number(product.price).toFixed(2)}`;
    details.append(name, price);

    const removeButton = document.createElement("button");
    removeButton.className = "delete";
    removeButton.type = "button";
    removeButton.textContent = "Delete";
    removeButton.addEventListener("click", () => deleteProduct(product.title, removeButton));

    item.append(details, removeButton);
    productList.append(item);
  }
}

async function loadProducts() {
  setMessage(listMessage, "Loading products...");
  try {
    renderProducts(await request("/"));
  } catch (error) {
    productList.replaceChildren();
    setMessage(listMessage, error.message, true);
  }
}

async function deleteProduct(title, button) {
  button.disabled = true;
  try {
    renderProducts(await request("/", {
      method: "DELETE",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ title }),
    }));
  } catch (error) {
    setMessage(listMessage, error.message, true);
    button.disabled = false;
  }
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const title = titleInput.value.trim();
  const price = Number(priceInput.value);

  if (!title || !Number.isFinite(price)) {
    setMessage(formMessage, "Enter a product name and a valid price.", true);
    return;
  }

  const submitButton = form.querySelector("button[type=submit]");
  submitButton.disabled = true;
  setMessage(formMessage, "Adding product...");

  try {
    renderProducts(await request("/", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ title, price }),
    }));
    form.reset();
    setMessage(formMessage, "Product added.");
    titleInput.focus();
  } catch (error) {
    setMessage(formMessage, error.message, true);
  } finally {
    submitButton.disabled = false;
  }
});

refreshButton.addEventListener("click", loadProducts);
loadProducts();
