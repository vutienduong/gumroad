import * as React from "react";

import { Layout } from "$app/components/ProductEdit/Layout";
import { useProductEditContext } from "$app/components/ProductEdit/state";
import { Textarea } from "$app/components/ui/Textarea";
import { TextField } from "$app/components/ui/TextField";

const MAX_CUSTOM_RECEIPT_TEXT_LENGTH = 500;
const MAX_VIEW_CONTENT_BUTTON_TEXT_LENGTH = 26;

export const ReceiptTab = () => {
  const { product, updateProduct } = useProductEditContext();

  const customReceiptLength = product.custom_receipt?.length || 0;
  const buttonTextLength = product.custom_view_content_button_text?.length || 0;

  return (
    <Layout>
      <div className="squished">
        <form>
          <section className="p-4! md:p-8!">
            <header>
              <h2>Receipt</h2>
              <p className="subdued">
                Customize your purchase receipt to add additional messaging or change the button text.
              </p>
            </header>

            <div className="form-group">
              <label htmlFor="custom_view_content_button_text">Button text</label>
              <TextField
                id="custom_view_content_button_text"
                value={product.custom_view_content_button_text || ""}
                onChange={(e) =>
                  updateProduct({ custom_view_content_button_text: e.target.value || null })
                }
                placeholder="View content"
                maxLength={MAX_VIEW_CONTENT_BUTTON_TEXT_LENGTH}
              />
              <div className="subdued text-sm">
                {buttonTextLength}/{MAX_VIEW_CONTENT_BUTTON_TEXT_LENGTH} characters
              </div>
            </div>

            <div className="form-group">
              <label htmlFor="custom_receipt">Custom message</label>
              <Textarea
                id="custom_receipt"
                value={product.custom_receipt || ""}
                onChange={(e) => updateProduct({ custom_receipt: e.target.value || null })}
                placeholder="Add a custom message to your purchase receipt..."
                rows={5}
                maxLength={MAX_CUSTOM_RECEIPT_TEXT_LENGTH}
              />
              <div className="subdued text-sm">
                {customReceiptLength}/{MAX_CUSTOM_RECEIPT_TEXT_LENGTH} characters
              </div>
              <p className="subdued text-sm mt-2">
                This message will appear on the purchase receipt email sent to customers. Use it to
                provide additional instructions, links, or information about your product.
              </p>
            </div>
          </section>
        </form>
      </div>
    </Layout>
  );
};
