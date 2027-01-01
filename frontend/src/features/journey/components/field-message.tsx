/** Validation message under a form field. */
export function FieldMessage({ id, message }: { id?: string; message?: string }) {
  return message ? (
    <p id={id} role="alert" className="text-sm text-destructive">
      {message}
    </p>
  ) : null;
}
